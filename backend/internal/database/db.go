// Package database connects the backend to MySQL and provides explicit demo seeding.
package database

import (
	"fmt"
	"log"
	"os"
	"time"

	"github.com/shopverse/backend/internal/models"
	"gorm.io/driver/mysql"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

var DB *gorm.DB

func Connect() {
	dbUser := getEnv("DB_USER", "shopverse")
	dbPassword := getEnv("DB_PASSWORD", "shopverse123")
	dbHost := getEnv("DB_HOST", "localhost")
	dbPort := getEnv("DB_PORT", "3306")
	dbName := getEnv("DB_NAME", "shopverse")

	dsn := fmt.Sprintf("%s:%s@tcp(%s:%s)/%s?charset=utf8mb4&parseTime=True&loc=Local",
		dbUser, dbPassword, dbHost, dbPort, dbName)

	if os.Getenv("DB_TLS") == "true" {
		dsn += "&tls=true"
	}

	var err error
	for i := 1; i <= 10; i++ {
		DB, err = gorm.Open(mysql.Open(dsn), &gorm.Config{
			Logger: logger.Default.LogMode(logger.Info),
		})
		if err == nil {
			break
		}
		log.Printf("Database connection attempt %d/10 failed: %v. Retrying in 5s...", i, err)
		time.Sleep(5 * time.Second)
	}
	if err != nil {
		log.Fatalf("Failed to connect to database after 10 attempts: %v", err)
	}

	pool, err := DB.DB()
	if err != nil {
		log.Fatalf("Failed to get the database connection pool: %v", err)
	}
	pool.SetMaxOpenConns(10)
	pool.SetMaxIdleConns(2)
	pool.SetConnMaxIdleTime(time.Minute)
	pool.SetConnMaxLifetime(5 * time.Minute)

	log.Println("Database connected successfully")
}

// SeedProducts inserts the demo catalog when the products table is empty.
func SeedProducts() {
	var count int64
	if err := DB.Model(&models.Product{}).Count(&count).Error; err != nil {
		log.Fatalf("Failed to check demo products: %v", err)
	}
	if count > 0 {
		return
	}

	products := []models.Product{
		// Puritan Book Collection
		{
			Name: "The Mortification of Sin — John Owen", Category: "Puritan Book Collection",
			Price: 10.00, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "The Pilgrim’s Progress — John Bunyan", Category: "Puritan Book Collection",
			Price: 9.99, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "The Religious Affections — Jonathan Edwards", Category: "Puritan Book Collection",
			Price: 19.00, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "A Body of Divinity — Thomas Watson", Category: "Puritan Book Collection",
			Price: 18.00, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "Precious Remedies Against Satan’s Devices — Thomas Brooks", Category: "Puritan Book Collection",
			Price: 11.00, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "Power Through Prayer — E. M. Bounds", Category: "Puritan Book Collection",
			Price: 8.99, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "The Art of Prophesying — William Perkins", Category: "Puritan Book Collection",
			Price: 10.00, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "The Heart of Christ — Thomas Goodwin", Category: "Puritan Book Collection",
			Price: 10.00, Color: "from-amber-700 to-yellow-900",
		},
		{
			Name: "The Reformed Pastor — Richard Baxter", Category: "Puritan Book Collection",
			Price: 12.00, Color: "from-amber-700 to-yellow-900",
		},
		// Bibles
		{
			Name: "ESV Personal Size Giant Print Bible, Caramel", Category: "Bibles",
			Price: 54.99, Color: "from-indigo-500 to-blue-600",
		},
		{
			Name: "ESV Value Large Print Compact Bible, Rose", Category: "Bibles",
			Price: 19.99, Color: "from-indigo-500 to-blue-600",
		},
		{
			Name: "The Jesus Storybook Bible", Category: "Bibles",
			Price: 24.99, Color: "from-indigo-500 to-blue-600",
		},
		// Devotionals
		{
			Name: "A Sacrifice of Praise and Thanksgiving", Category: "Devotionals",
			Price: 19.99, Color: "from-emerald-500 to-teal-600",
		},
		{
			Name: "Long Story Short", Category: "Devotionals",
			Price: 29.99, Color: "from-emerald-500 to-teal-600",
		},
		{
			Name: "Indescribable", Category: "Devotionals",
			Price: 18.99, Color: "from-emerald-500 to-teal-600",
		},
		// Prayer Journals
		{
			Name: "My Morning Prayer & Praise Journal", Category: "Prayer Journals",
			Price: 9.99, Color: "from-violet-500 to-purple-600",
		},
		{
			Name: "Brown Cross Spiral Flexcover Journal", Category: "Prayer Journals",
			Price: 5.99, Color: "from-violet-500 to-purple-600",
		},
		{
			Name: "I Am Wonderfully Made Spiral Journal", Category: "Prayer Journals",
			Price: 6.99, Color: "from-violet-500 to-purple-600",
		},
		// Apparel
		{
			Name: "Yesterday Today and Forever Christian T-Shirt", Category: "Apparel",
			Price: 18.99, Color: "from-blue-500 to-cyan-500",
		},
		{
			Name: "Cross & Light Short-Sleeve Button-Down Shirt", Category: "Apparel",
			Price: 19.89, Color: "from-blue-500 to-cyan-500",
		},
		{
			Name: "God Is Good Embroidered Baseball Cap", Category: "Apparel",
			Price: 7.49, Color: "from-blue-500 to-cyan-500",
		},
		// Jewelry
		{
			Name: "Cross Link Necklace", Category: "Jewelry",
			Price: 14.99, Color: "from-rose-500 to-pink-600",
		},
		{
			Name: "Genuine Leather Black Cross Bracelet", Category: "Jewelry",
			Price: 16.99, Color: "from-rose-500 to-pink-600",
		},
		{
			Name: "18K Gold-Plated Cross Hoop Earrings", Category: "Jewelry",
			Price: 5.99, Color: "from-rose-500 to-pink-600",
		},
		// Gifts
		{
			Name: "It Is Well With My Soul Tote Bag", Category: "Gifts",
			Price: 2.99, Color: "from-purple-500 to-indigo-600",
		},
		{
			Name: "All Things Are Possible Keyring", Category: "Gifts",
			Price: 6.99, Color: "from-purple-500 to-indigo-600",
		},
		{
			Name: "Amazing Grace Shells Water Bottle", Category: "Gifts",
			Price: 34.99, Color: "from-purple-500 to-indigo-600",
		},
		// Home Décor
		{
			Name: "As For Me & My Household Wall Cross", Category: "Home Décor",
			Price: 4.99, Color: "from-amber-500 to-orange-600",
		},
		{
			Name: "Framed Mountain Wall Art with Scripture", Category: "Home Décor",
			Price: 21.99, Color: "from-amber-500 to-orange-600",
		},
		{
			Name: "Praying Hands Wall-Mounted Key Holder", Category: "Home Décor",
			Price: 25.00, Color: "from-amber-500 to-orange-600",
		},
		// Writing Supplies
		{
			Name: "Bible Marking Pens", Category: "Writing Supplies",
			Price: 12.99, Color: "from-slate-500 to-gray-600",
		},
	}

	if err := DB.Create(&products).Error; err != nil {
		log.Fatalf("Failed to seed demo products: %v", err)
	}
	log.Println("Database seeded with sample products")
}

func getEnv(key, fallback string) string {
	if value, ok := os.LookupEnv(key); ok {
		return value
	}
	return fallback
}
