const assetBaseUrl = (import.meta.env.VITE_ASSET_BASE_URL || '').trim().replace(/\/+$/, '')

export function productImageUrl(imageUrl) {
  if (assetBaseUrl && imageUrl?.startsWith('/product-images/')) {
    return `${assetBaseUrl}${imageUrl}`
  }
  return imageUrl
}
