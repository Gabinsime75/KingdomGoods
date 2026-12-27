package handlers

import (
	"encoding/json"
	"io"
	"net/http/httptest"
	"os"
	"strings"
	"testing"

	"github.com/gofiber/fiber/v2"
	"github.com/shopverse/backend/internal/database"
	"gorm.io/driver/mysql"
	"gorm.io/gorm"
)

func TestCustomerIsolationMySQL(t *testing.T) {
	dsn := os.Getenv("KG_ISOLATION_TEST_DSN")
	if dsn == "" {
		t.Skip("set KG_ISOLATION_TEST_DSN to run the MySQL isolation test")
	}

	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{})
	if err != nil {
		t.Fatal(err)
	}
	pool, err := db.DB()
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = pool.Close() })

	var schema string
	if err := db.Raw("SELECT DATABASE()").Scan(&schema).Error; err != nil {
		t.Fatal(err)
	}
	if schema != "kingdomgoods_isolation_test" {
		t.Fatal("isolation fixtures require the disposable kingdomgoods_isolation_test schema")
	}

	tx := db.Begin()
	if tx.Error != nil {
		t.Fatal(tx.Error)
	}
	previous := database.DB
	database.DB = tx
	t.Cleanup(func() {
		database.DB = previous
		_ = tx.Rollback().Error
	})

	fixtures := []string{
		"INSERT INTO users (id, name, email, password_hash) VALUES (1, 'Customer A', 'a@example.test', '!test'), (2, 'Customer B', 'b@example.test', '!test')",
		"INSERT INTO products (id, name, price) VALUES (1, 'Test product', 12.50)",
		"INSERT INTO cart_items (id, user_id, product_id, quantity) VALUES (1, 1, 1, 2)",
		"INSERT INTO orders (id, user_id, total_amount, status) VALUES (1, 1, 25.00, 'confirmed')",
	}
	for _, statement := range fixtures {
		if err := tx.Exec(statement).Error; err != nil {
			t.Fatal(err)
		}
	}

	app := fiber.New()
	for _, customer := range []struct {
		path string
		id   uint
	}{{"/owner", 1}, {"/other", 2}} {
		group := app.Group(customer.path, func(c *fiber.Ctx) error {
			c.Locals("userID", customer.id)
			return c.Next()
		})
		group.Get("/cart", GetCart)
		group.Get("/orders", GetOrders)
		group.Put("/cart/:id", UpdateCartItem)
		group.Delete("/cart/:id", RemoveCartItem)
	}

	request := func(method, path, body string) (int, []byte) {
		t.Helper()
		req := httptest.NewRequest(method, path, strings.NewReader(body))
		if body != "" {
			req.Header.Set("Content-Type", "application/json")
		}
		res, err := app.Test(req)
		if err != nil {
			t.Fatal(err)
		}
		defer res.Body.Close()
		payload, err := io.ReadAll(res.Body)
		if err != nil {
			t.Fatal(err)
		}
		return res.StatusCode, payload
	}

	for _, resource := range []string{"/cart", "/orders"} {
		for _, customer := range []struct {
			path string
			want int
		}{{"/owner", 1}, {"/other", 0}} {
			status, body := request("GET", customer.path+resource, "")
			var rows []json.RawMessage
			if err := json.Unmarshal(body, &rows); status != 200 || err != nil || len(rows) != customer.want {
				t.Fatalf("GET %s: status %d, rows %d, want 200 and %d rows (decode error: %v)",
					customer.path+resource, status, len(rows), customer.want, err)
			}
		}
	}

	for _, mutation := range []struct {
		method string
		body   string
	}{{"PUT", `{"quantity":9}`}, {"DELETE", ""}} {
		status, _ := request(mutation.method, "/other/cart/1", mutation.body)
		if status != 403 && status != 404 &&
			!(mutation.method == "DELETE" && (status == 200 || status == 204)) {
			t.Fatalf("%s as another customer returned unexpected status %d", mutation.method, status)
		}
		var item struct {
			UserID   uint
			Quantity int
		}
		err := tx.Table("cart_items").Where("id = ?", 1).Take(&item).Error
		if err != nil || item.UserID != 1 || item.Quantity != 2 {
			t.Fatalf("%s as another customer changed the owner's cart item: %+v, err=%v",
				mutation.method, item, err)
		}
	}
}
