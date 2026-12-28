export interface Product {
  id: number
  name: string
  category: string
  price: number
  stock_quantity?: number
  original_price?: number
  image_url?: string
  rating?: number
  review_count?: number
  badge?: string
}

interface CatalogFilters {
  category?: string
  search?: string
}

interface CatalogClient {
  get(
    path: string,
    options: { params?: CatalogFilters; signal?: AbortSignal }
  ): Promise<{ data: unknown }>
}

function isProduct(value: unknown): value is Product {
  if (typeof value !== 'object' || value === null) return false

  const product = value as Record<string, unknown>
  return (
    typeof product.id === 'number' && Number.isSafeInteger(product.id) && product.id > 0 &&
    typeof product.name === 'string' &&
    typeof product.category === 'string' &&
    typeof product.price === 'number' && Number.isFinite(product.price) &&
    (product.stock_quantity === undefined ||
      (typeof product.stock_quantity === 'number' &&
        Number.isSafeInteger(product.stock_quantity) && product.stock_quantity >= 0)) &&
    [product.original_price, product.rating, product.review_count].every(
      field => field === undefined || (typeof field === 'number' && Number.isFinite(field))
    ) &&
    [product.image_url, product.badge].every(
      field => field === undefined || typeof field === 'string'
    )
  )
}

export async function listProducts(
  api: CatalogClient,
  filters: CatalogFilters,
  signal?: AbortSignal
): Promise<Product[]> {
  const { data } = await api.get('/api/products', { params: filters, signal })
  if (data === null) return [] // Go can encode an empty nil slice as null.
  if (!Array.isArray(data) || !data.every(isProduct)) {
    throw new Error('Unexpected product catalog response')
  }
  return data
}

export async function getProduct(
  api: CatalogClient,
  id: number,
  signal?: AbortSignal
): Promise<Product> {
  const { data } = await api.get(`/api/products/${id}`, { signal })
  if (!isProduct(data) || data.id !== id) {
    throw new Error('Unexpected product response')
  }
  return data
}
