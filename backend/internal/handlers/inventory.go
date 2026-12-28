package handlers

import (
	"errors"
	"log"
	"math"

	"github.com/gofiber/fiber/v2"
	"github.com/shopverse/backend/internal/database"
	"github.com/shopverse/backend/internal/models"
	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

const maxCartQuantity = 99

func validCartQuantity(quantity int) bool {
	return quantity >= 1 && quantity <= maxCartQuantity
}

func inventoryError(c *fiber.Ctx, err error, message string) error {
	var response *fiber.Error
	if errors.As(err, &response) {
		return c.Status(response.Code).JSON(fiber.Map{"error": response.Message})
	}
	log.Printf("%s: %v", message, err)
	return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": message})
}

// The user row serializes cart additions, edits and checkout for that customer.
func withLockedCustomer(userID uint, work func(*gorm.DB) error) error {
	return database.DB.Transaction(func(tx *gorm.DB) error {
		var user models.User
		if err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).
			Select("id").First(&user, userID).Error; err != nil {
			return err
		}
		return work(tx)
	})
}

func findInventoryProduct(tx *gorm.DB, productID uint) (models.Product, error) {
	var product models.Product
	err := tx.First(&product, productID).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return product, fiber.NewError(fiber.StatusNotFound, "Product not found")
	}
	return product, err
}

func checkCartStock(tx *gorm.DB, userID uint, product models.Product, excludedItemID uint, quantity int) error {
	query := tx.Model(&models.CartItem{}).
		Where("user_id = ? AND product_id = ?", userID, product.ID)
	if excludedItemID != 0 {
		query = query.Where("id <> ?", excludedItemID)
	}
	var current int64
	if err := query.Select("COALESCE(SUM(quantity), 0)").Scan(&current).Error; err != nil {
		return err
	}
	if current > int64(maxCartQuantity-quantity) {
		return fiber.NewError(fiber.StatusBadRequest, "A cart can contain at most 99 units of one product")
	}
	if current+int64(quantity) > int64(product.StockQuantity) {
		return fiber.NewError(fiber.StatusConflict, "Not enough stock for the requested quantity")
	}
	return nil
}

func addInventoryItem(userID uint, req models.AddToCartRequest) (models.CartItem, bool, error) {
	var item models.CartItem
	var created bool
	err := withLockedCustomer(userID, func(tx *gorm.DB) error {
		product, err := findInventoryProduct(tx, req.ProductID)
		if err != nil {
			return err
		}
		if err := checkCartStock(tx, userID, product, 0, req.Quantity); err != nil {
			return err
		}
		err = tx.Clauses(clause.Locking{Strength: "UPDATE"}).
			Where("user_id = ? AND product_id = ?", userID, req.ProductID).First(&item).Error
		switch {
		case errors.Is(err, gorm.ErrRecordNotFound):
			item = models.CartItem{UserID: userID, ProductID: req.ProductID, Quantity: req.Quantity}
			if err := tx.Create(&item).Error; err != nil {
				return err
			}
			created = true
		case err != nil:
			return err
		default:
			item.Quantity += req.Quantity
			if err := tx.Model(&item).Update("quantity", item.Quantity).Error; err != nil {
				return err
			}
		}
		item.Product = product
		return nil
	})
	return item, created, err
}

func updateInventoryItem(userID uint, id string, quantity int) (models.CartItem, error) {
	var item models.CartItem
	err := withLockedCustomer(userID, func(tx *gorm.DB) error {
		err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).
			Where("id = ? AND user_id = ?", id, userID).First(&item).Error
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return fiber.NewError(fiber.StatusNotFound, "Cart item not found")
		}
		if err != nil {
			return err
		}

		product, err := findInventoryProduct(tx, item.ProductID)
		if err != nil {
			return err
		}
		if err := checkCartStock(tx, userID, product, item.ID, quantity); err != nil {
			return err
		}
		if err := tx.Model(&item).Update("quantity", quantity).Error; err != nil {
			return err
		}
		item.Quantity = quantity
		item.Product = product
		return nil
	})
	return item, err
}

func createInventoryOrder(userID uint) (models.Order, error) {
	var order models.Order
	err := withLockedCustomer(userID, func(tx *gorm.DB) error {
		var cart []models.CartItem
		// Lock cart rows and process products in the same order across checkouts.
		if err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).
			Where("user_id = ?", userID).Order("product_id, id").Find(&cart).Error; err != nil {
			return err
		}
		if len(cart) == 0 {
			return fiber.NewError(fiber.StatusBadRequest, "Cart is empty")
		}

		items, total, err := consumeOrderStock(tx, cart)
		if err != nil {
			return err
		}
		order = models.Order{
			UserID:      userID,
			TotalAmount: total,
			Status:      "confirmed",
			Items:       items,
		}
		if err := tx.Create(&order).Error; err != nil {
			return err
		}
		if err := tx.Where("user_id = ?", userID).Delete(&models.CartItem{}).Error; err != nil {
			return err
		}
		return tx.Preload("Items.Product").First(&order, order.ID).Error
	})
	return order, err
}

func consumeOrderStock(tx *gorm.DB, cart []models.CartItem) ([]models.OrderItem, float64, error) {
	const maxAmountCents int64 = 9_999_999_999_999 // DECIMAL(13,2) limit.
	var totalCents int64
	items := make([]models.OrderItem, 0, len(cart))
	quantities := make(map[uint]int)
	for _, item := range cart {
		if !validCartQuantity(item.Quantity) || quantities[item.ProductID] > maxCartQuantity-item.Quantity {
			return nil, 0, fiber.NewError(fiber.StatusBadRequest, "Cart contains an invalid quantity")
		}
		quantities[item.ProductID] += item.Quantity
		product, err := findInventoryProduct(tx.Clauses(clause.Locking{Strength: "UPDATE"}), item.ProductID)
		if err != nil {
			return nil, 0, err
		}
		if product.StockQuantity < uint32(item.Quantity) {
			return nil, 0, fiber.NewError(fiber.StatusConflict, "Not enough stock for the requested quantity")
		}
		roundedCents := math.Round(product.Price * 100)
		if !(roundedCents > 0 && roundedCents <= float64(maxAmountCents)) {
			return nil, 0, fiber.NewError(fiber.StatusBadRequest, "Cart contains an invalid price")
		}
		priceCents := int64(roundedCents)
		quantity := int64(item.Quantity)
		if quantity > (maxAmountCents-totalCents)/priceCents {
			return nil, 0, fiber.NewError(fiber.StatusBadRequest, "Order total exceeds the supported amount")
		}
		if err := tx.Model(&product).UpdateColumn("stock_quantity", product.StockQuantity-uint32(item.Quantity)).Error; err != nil {
			return nil, 0, err
		}
		totalCents += priceCents * quantity
		items = append(items, models.OrderItem{
			ProductID: item.ProductID,
			Quantity:  item.Quantity,
			Price:     float64(priceCents) / 100,
		})
	}
	return items, float64(totalCents) / 100, nil
}
