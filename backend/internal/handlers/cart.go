package handlers

import (
	"log"

	"github.com/gofiber/fiber/v2"
	"github.com/shopverse/backend/internal/database"
	"github.com/shopverse/backend/internal/models"
)

func GetCart(c *fiber.Ctx) error {
	userID := c.Locals("userID").(uint)

	var items []models.CartItem
	if result := database.DB.Preload("Product").Where("user_id = ?", userID).Find(&items); result.Error != nil {
		log.Printf("Error fetching cart: %v", result.Error)
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{
			"error": "Failed to fetch cart",
		})
	}

	return c.JSON(items)
}

func AddToCart(c *fiber.Ctx) error {
	userID := c.Locals("userID").(uint)

	req := models.AddToCartRequest{Quantity: 1}
	if err := c.BodyParser(&req); err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Invalid request body",
		})
	}

	if req.ProductID == 0 {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Product ID is required",
		})
	}
	if !validCartQuantity(req.Quantity) {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Quantity must be between 1 and 99",
		})
	}

	item, created, err := addInventoryItem(userID, req)
	if err != nil {
		return inventoryError(c, err, "Failed to add item to cart")
	}
	if created {
		return c.Status(fiber.StatusCreated).JSON(item)
	}
	return c.JSON(item)
}

func UpdateCartItem(c *fiber.Ctx) error {
	userID := c.Locals("userID").(uint)
	id := c.Params("id")

	var req models.UpdateCartRequest
	if err := c.BodyParser(&req); err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Invalid request body",
		})
	}
	if !validCartQuantity(req.Quantity) {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Quantity must be between 1 and 99",
		})
	}

	item, err := updateInventoryItem(userID, id, req.Quantity)
	if err != nil {
		return inventoryError(c, err, "Failed to update cart item")
	}
	return c.JSON(item)
}

func RemoveCartItem(c *fiber.Ctx) error {
	userID := c.Locals("userID").(uint)
	id := c.Params("id")

	result := database.DB.Where("id = ? AND user_id = ?", id, userID).Delete(&models.CartItem{})
	if result.RowsAffected == 0 {
		return c.Status(fiber.StatusNotFound).JSON(fiber.Map{
			"error": "Cart item not found",
		})
	}

	return c.JSON(fiber.Map{"message": "Item removed from cart"})
}
