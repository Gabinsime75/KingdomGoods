-- Import the six homepage collections into the local Day 10 schema.
-- Requires 0004_product_images.sql. Listing image URLs are for local preview.
USE kingdomgoods_day10;
SET NAMES utf8mb4;

CREATE TEMPORARY TABLE homepage_catalog (
    name VARCHAR(255) NOT NULL PRIMARY KEY,
    category VARCHAR(100) NOT NULL,
    price DECIMAL(13,2) NOT NULL,
    image_url VARCHAR(2048) NOT NULL
) CHARACTER SET utf8mb4;

INSERT INTO homepage_catalog (name, category, price, image_url) VALUES
    ('Soundcore Q20i Wireless ANC Headphones', 'Electronics', 69.99, 'https://us.soundcore.com/cdn/shop/files/51QSktkLy1L._AC_SY300_SX300_QL70_FMwebp_3840x_2f020e7d-920a-4774-b4f5-7958083e0356.webp?v=1770960474&width=1445'),
    ('Anker Nano 30W USB-C Charger', 'Electronics', 15.99, 'https://cdn.shopify.com/s/files/1/1034/7603/5955/files/SKU-04-Phantom_Black_3840x.png?v=1796799228'),
    ('Anker 341 7-in-1 USB-C Hub', 'Electronics', 39.99, 'https://cdn.shopify.com/s/files/1/1034/7603/5955/files/61thMtrP5rL.png?v=1796797855&width=1600'),
    ('Logitech M185 Wireless Mouse', 'Electronics', 17.99, 'https://resource.logitech.com/content/dam/logitech/en/products/mice/m185/m185-feature-02.jpg'),
    ('Soundcore Select 4 Go Bluetooth Speaker', 'Electronics', 34.99, 'https://soundcoreusa.myshopify.com/cdn/shop/files/pearl-blue.png'),
    ('Yesterday Today and Forever Christian T-Shirt', 'Clothing', 18.99, 'https://cdn.media.amplience.net/s/mardel/4283560-4283560-03062026-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Every Wear Oxford Button-Down Shirt, Neutral XL', 'Clothing', 30.00, 'https://target.scene7.com/is/image/Target/GUEST_7ca23ef7-b9b6-4094-a178-f8358ee14fc7?fmt=pjpeg&hei=600&wid=600'),
    ('God Is Good Embroidered Baseball Cap', 'Clothing', 7.49, 'https://cdn.media.amplience.net/s/mardel/4297914-4297914-10052026-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Seek and You Will Find T-Shirt', 'Clothing', 20.99, 'https://cdn.media.amplience.net/s/mardel/3756145-3756145-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Jesus Is My Rock Hoodie', 'Clothing', 39.99, 'https://www.kerusso.com/cdn/shop/files/HPS5427-Jesus-Is-My-Rock-male-MODEL-1200.jpg?v=1783432540&width=3840'),
    ('It Is Well With My Soul Tote Bag', 'Accessories', 2.99, 'https://cdn.media.amplience.net/s/mardel/4198206-4198206-05092025-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('All Things Are Possible Keyring', 'Accessories', 6.99, 'https://cdn.media.amplience.net/s/mardel/4185658-4185658-10212024-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Lord’s Prayer Cross & Ring Charm Necklace', 'Accessories', 12.99, 'https://cdn.media.amplience.net/s/mardel/4288296-4288296-07282026-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Blessed Beaded Bracelet Stack', 'Accessories', 8.49, 'https://cdn.media.amplience.net/s/mardel/4297071-4297071-09292026-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Woman of Faith Bible Cover, Blue XL', 'Accessories', 15.99, 'https://cdn.media.amplience.net/s/mardel/4297014-4297014-10052026-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Big Trouble Whole Bean Coffee, 12 oz', 'Food & Drinks', 19.50, 'https://counterculturecoffee.com/cdn/shop/files/BigTrouble_Main_470x.jpg?v=1749045429'),
    ('Hot Cinnamon Spice Tea, 20 Sachets', 'Food & Drinks', 12.50, 'https://www.harney.com/cdn/shop/files/2024_Classic_20_Count_Sachet_Hot_Cinnamon_Spice_35001.jpg?v=1773681302&width=1110'),
    ('Dark Chocolate Peanut Butter Cups, 1.4 oz', 'Food & Drinks', 2.79, 'https://target.scene7.com/is/image/Target/GUEST_9f944ef1-c1c9-497f-bd52-6d18e84a13c4?fmt=pjpeg&hei=600&wid=600'),
    ('Unsalted Raw Mixed Nuts, 9.5 oz', 'Food & Drinks', 5.99, 'https://target.scene7.com/is/image/Target/GUEST_2630b8f6-0bf0-4a60-8b8d-ebc989fc2ff8?fmt=pjpeg&hei=600&wid=600'),
    ('Pomegranate Dragon Fruit Sparkling Water, 8-Pack', 'Food & Drinks', 3.69, 'https://target.scene7.com/is/image/Target/GUEST_4cf8c2c1-9ac2-4a1a-9ed8-c707a8dc4e59?fmt=pjpeg&hei=600&wid=600'),
    ('Yonex EZONE 100 (2025) Tennis Racquet', 'Sports', 305.00, 'https://img.tennis-warehouse.com/watermark/rs.php?nw=455&path=EZ10BB-1.jpg'),
    ('Penn Championship Extra Duty Tennis Balls, 24 Cans (72 Balls)', 'Sports', 84.95, 'https://img.tennis-warehouse.com/watermark/rs.php?nw=455&path=PCHAMPXD-1.jpg'),
    ('Yonex Super Grap Overgrips, Black 3-Pack', 'Sports', 8.00, 'https://img.tennis-warehouse.com/watermark/rs.php?nw=455&path=YSOG-BK-1.jpg'),
    ('Yonex Wide Sweat Wristband, White', 'Sports', 8.00, 'https://us.yonex.com/cdn/shop/files/AC494_011.jpg?v=1751909976&width=1445'),
    ('Yonex Power Cushion Eclipsion 5 Men''s Tennis Shoes, White', 'Sports', 145.00, 'https://img.tennis-warehouse.com/watermark/rs.php?nw=455&path=YPCE5WH-1.jpg'),
    ('As For Me & My Household Wall Cross', 'Home & Living', 4.99, 'https://cdn.media.amplience.net/s/mardel/3973757-3973757-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Framed Mountain Wall Art with Scripture', 'Home & Living', 21.99, 'https://cdn.media.amplience.net/s/mardel/4296554-4296554-09252026-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Praying Hands Wall-Mounted Key Holder', 'Home & Living', 25.00, 'https://apollolanding.com/cdn/shop/files/Praying-Hands-Wall-Mounted-Key-Holder-_-Handcrafted-Metal-Key-Rack-_-Made-in-USA-Decor-Knights-Home-Decor-125781718_600x.jpg?v=1781156965'),
    ('Be Still & Know Tulips Framed Wall Art', 'Home & Living', 26.99, 'https://cdn.media.amplience.net/s/mardel/4275608-4275608-07012026-IMGSET?fmt=webp&h=544&sm=mc&w=544'),
    ('Everlasting Love Tabletop Décor', 'Home & Living', 3.79, 'https://cdn.media.amplience.net/s/mardel/4254082-4254082-10032025-IMGSET?fmt=webp&h=544&sm=mc&w=544');

START TRANSACTION;

-- Keep prior Sports products and their IDs available to carts and orders.
UPDATE products
SET category = 'Fitness & Recreation'
WHERE category = 'Sports'
  AND name IN (
      'Gaiam Premium Yoga Mat, Granite Storm',
      'PRCTZ Resistance Band Set',
      'PRCTZ Essential 10 ft Cable Jump Rope',
      'Nike Pitch Train Soccer Ball',
      'Igloo Sport Sipper Bottle, 24 oz'
  );

-- Keep the product IDs referenced by any existing carts or order items.
UPDATE products AS p
JOIN homepage_catalog AS c ON CAST(p.name AS BINARY) = CAST(c.name AS BINARY)
SET p.category = c.category,
    p.price = c.price,
    p.image_url = COALESCE(NULLIF(p.image_url, ''), c.image_url);

INSERT INTO products (
    name, category, price, original_price, rating, review_count,
    badge, emoji, color, image_url, created_at
)
SELECT c.name, c.category, c.price, 0, 0, 0, '', '', '', c.image_url, NOW(3)
FROM homepage_catalog AS c
WHERE NOT EXISTS (
    SELECT 1 FROM products AS p WHERE CAST(p.name AS BINARY) = CAST(c.name AS BINARY)
);

COMMIT;

SELECT category, COUNT(*) AS items
FROM products
WHERE category IN ('Electronics', 'Clothing', 'Accessories', 'Food & Drinks', 'Sports', 'Home & Living')
GROUP BY category
ORDER BY category;
