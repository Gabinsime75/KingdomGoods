package handlers

import (
	"log"

	"github.com/gofiber/fiber/v2"
	"github.com/shopverse/backend/internal/database"
	"github.com/shopverse/backend/internal/models"
)

func GetOrders(c *fiber.Ctx) error {
	userID := c.Locals("userID").(uint)

	var orders []models.Order
	if result := database.DB.Preload("Items.Product").Where("user_id = ?", userID).Order("created_at DESC").Find(&orders); result.Error != nil {
		log.Printf("Error fetching orders: %v", result.Error)
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{
			"error": "Failed to fetch orders",
		})
	}

	return c.JSON(orders)
}

func CreateOrder(c *fiber.Ctx) error {
	userID := c.Locals("userID").(uint)
	order, err := createInventoryOrder(userID)
	if err != nil {
		return inventoryError(c, err, "Failed to create order")
	}
	return c.Status(fiber.StatusCreated).JSON(order)
}
