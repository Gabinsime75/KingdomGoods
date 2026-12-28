-- Load the three new hero categories for local Day 10 preview.
-- Sports already has five products in the homepage catalog.
USE kingdomgoods_day10;
SET NAMES utf8mb4;

CREATE TEMPORARY TABLE hero_catalog (
    name VARCHAR(255) NOT NULL PRIMARY KEY,
    category VARCHAR(100) NOT NULL,
    price DECIMAL(13,2) NOT NULL,
    image_url VARCHAR(2048) NOT NULL
) CHARACTER SET utf8mb4;

INSERT INTO hero_catalog (name, category, price, image_url) VALUES
    ('Soundcore P20i Wireless Earbuds, Black', 'Audio', 39.99, 'https://cdn.shopify.com/s/files/1/0516/3761/6830/files/20260304-121406_3840x.png?v=1772597724'),
    ('Soundcore Q30 Noise-Cancelling Headphones', 'Audio', 79.99, 'https://cdn.shopify.com/s/files/1/0516/3761/6830/files/A3028013_product_image_01_V1_3840x.png?v=1749638332'),
    ('JBL Go 4 Bluetooth Speaker, Pink', 'Audio', 49.95, 'https://www.jbl.com/dw/image/v2/BFND_PRD/on/demandware.static/-/Sites-masterCatalog_Harman/default/dw0803231b/JBL_GO_4_HERO_PINK_49713_x2%20%281%29.png?sh=535&sw=535'),
    ('Sony MDR-ZX110 Wired On-Ear Headphones, Black', 'Audio', 24.99, 'https://content.abt.com/image.php/16723e594523810f409c90e898546695?canvas=&height=750&image=%2Fmedia%2Fimages%2Fproducts%2FBDP_Images%2Fbig_MDRZX110B.jpg&width=750'),
    ('Logitech G Yeti Nano USB Microphone', 'Audio', 119.99, 'https://resource.logitechg.com/content/dam/gaming/en/products/streaming-gear/yeti-nano-usb-microphone/2025/yeti-nano-cardioid-omni.jpg'),
    ('Fitbit Inspire 3, Midnight Zen', 'Wearables', 99.95, 'https://www.pcrichard.com/dw/image/v2/BFXM_PRD/on/demandware.static/-/Sites-pcrichard-master-product-catalog/default/dwb17a7b6e/images/hires/AZ2_FB424BKBK-US.jpg?sh=800&sm=fit&sw=800'),
    ('Fitbit Charge 6, Obsidian', 'Wearables', 159.95, 'https://i5.walmartimages.com/seo/Fitbit-Charge-6-Fitness-Tracker-with-Heart-Rate-GPS-Premium-Membership-Health-Tools-Obsidian-Black_be3fd220-fa23-4e3c-9863-bb87717a3c46.6950e0888dc224dce31d7eb697c3f15c.jpeg'),
    ('Amazfit Bip 6 Smartwatch, Black', 'Wearables', 79.99, 'https://us.amazfit.com/cdn/shop/files/Pamir_45_b21d2a6c-d7bf-4d0f-9cd8-99fdd5de9731.png?v=1742891101&width=416'),
    ('Garmin vívosmart 5, Black Large', 'Wearables', 149.99, 'https://s3.us-east-1.amazonaws.com/product-image-bucket-prod-us/589243-Product-0-I-637871749377431026.jpg'),
    ('Apple Watch SE 3 GPS, Midnight 40 mm, Refurbished', 'Wearables', 209.00, 'https://multimedia.bbycastatic.ca/multimedia/products/1500x1500/194/19451/19451669.jpg'),
    ('Logitech Pebble Keys 2 K380s Keyboard', 'Tech', 39.99, 'https://resource.logitech.com/content/dam/logitech/en/products/keyboards/pebble-keys-2-k380s/pebble-keys-2-k380s-feature-2.jpg'),
    ('Logitech C920s Pro HD Webcam', 'Tech', 69.99, 'https://resource.logitech.com/content/dam/logitech/en/products/webcams/c920s/c920s-feature-2.jpg'),
    ('Anker Nano 30W USB-C Power Bank, 10,000 mAh', 'Tech', 49.99, 'https://cdn.shopify.com/s/files/1/1034/7603/5955/files/5_a7a61bbb-8693-46f2-8d44-de814496fc62.png?v=1796797938&width=1600'),
    ('SanDisk Ultra Dual Drive Luxe USB-C, 128 GB', 'Tech', 35.99, 'https://admin.js.qa/cdn-cgi/image/format%3Dwebp%2Cquality%3D80/media/catalog/product/6/0/603001000004020_1.jpg'),
    ('heyday Plaid Lap Desk', 'Tech', 24.99, 'https://target.scene7.com/is/image/Target/GUEST_652528fb-8cc7-4c3d-97dc-e0fc63354537?fmt=pjpeg&hei=300&wid=300');

START TRANSACTION;

UPDATE products AS p
JOIN hero_catalog AS c ON CAST(p.name AS BINARY) = CAST(c.name AS BINARY)
SET p.category = c.category,
    p.price = c.price,
    p.image_url = COALESCE(NULLIF(p.image_url, ''), c.image_url);

INSERT INTO products (
    name, category, price, original_price, rating, review_count,
    badge, emoji, color, image_url, created_at
)
SELECT c.name, c.category, c.price, 0, 0, 0, '', '', '', c.image_url, NOW(3)
FROM hero_catalog AS c
WHERE NOT EXISTS (
    SELECT 1 FROM products AS p WHERE CAST(p.name AS BINARY) = CAST(c.name AS BINARY)
);

COMMIT;

SELECT category, COUNT(*) AS items
FROM products
WHERE category IN ('Audio', 'Wearables', 'Tech', 'Sports')
GROUP BY category
ORDER BY category;
