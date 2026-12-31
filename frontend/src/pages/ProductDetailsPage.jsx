import { useContext, useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { ArrowLeft, Package, ShoppingBag } from 'lucide-react'
import { AppContext } from '../App'
import { getProduct } from '../api/catalog'
import { productImageUrl } from '../api/productImageUrl'
import './product-detail.css'

const dollars = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' })

function ProductDetail({ id }) {
  const { api, user, addToCart } = useContext(AppContext)
  const [result, setResult] = useState({ status: 'loading' })
  const [attempt, setAttempt] = useState(0)
  const [brokenImage, setBrokenImage] = useState(false)
  const [adding, setAdding] = useState(false)
  const [cartError, setCartError] = useState(false)

  useEffect(() => {
    const controller = new AbortController()
    getProduct(api, id, controller.signal)
      .then(product => {
        if (!controller.signal.aborted) setResult({ status: 'ready', product })
      })
      .catch(error => {
        if (!controller.signal.aborted) {
          setResult({ status: error?.response?.status === 404 ? 'missing' : 'error' })
        }
      })
    return () => controller.abort()
  }, [api, id, attempt])

  async function handleAddToCart() {
    setAdding(true)
    setCartError(false)
    try {
      await addToCart(id)
    } catch (error) {
      setCartError(error?.response?.status === 409
        ? 'The requested quantity is no longer available.'
        : 'Couldn’t add this product to your cart. Please try again.')
    } finally {
      setAdding(false)
    }
  }

  if (result.status === 'loading') return <p role="status">Loading product…</p>
  if (result.status === 'missing') return <h1>Product not found</h1>
  if (result.status === 'error') return (
    <div>
      <h1>Couldn’t load this product</h1>
      <button className="kg-button kg-button-primary" type="button" onClick={() => {
        setResult({ status: 'loading' })
        setAttempt(current => current + 1)
      }}>Try again</button>
    </div>
  )

  const { product } = result
  const soldOut = product.stock_quantity === 0
  return (
    <article className="kg-detail-grid">
      <div className="kg-detail-image">
        {product.image_url && !brokenImage ? (
          <img src={productImageUrl(product.image_url)} alt={product.name} onError={() => setBrokenImage(true)} />
        ) : (
          <Package size={52} strokeWidth={1.2} aria-hidden="true" />
        )}
      </div>
      <div className="kg-detail-copy">
        <Link className="kg-text-link" to={`/products?${new URLSearchParams({ category: product.category })}`}>
          {product.category}
        </Link>
        <h1>{product.name}</h1>
        <p className="kg-detail-prices">
          <strong>{dollars.format(product.price)}</strong>
          {product.original_price > product.price && <del>{dollars.format(product.original_price)}</del>}
        </p>
        {typeof product.stock_quantity === 'number' && (
          <p className={soldOut ? 'kg-stock kg-stock-unavailable' : 'kg-stock'}>
            {soldOut ? 'Out of stock' : 'In stock'}
          </p>
        )}
        {soldOut ? null : user ? (
          <button className="kg-button kg-button-primary" type="button" disabled={adding} onClick={handleAddToCart}>
            <ShoppingBag size={18} aria-hidden="true" />
            {adding ? 'Adding…' : 'Add to cart'}
          </button>
        ) : (
          <Link className="kg-button kg-button-primary" to="/auth">Sign in to add to cart</Link>
        )}
        {cartError && <p role="alert">{cartError}</p>}
      </div>
    </article>
  )
}

export default function ProductDetailsPage() {
  const { productId } = useParams()
  const id = Number(productId)
  const valid = /^[1-9]\d*$/.test(productId || '') && Number.isSafeInteger(id)
  return (
    <div className="kg-detail">
      <div className="kg-shell kg-detail-shell">
        <Link className="kg-text-link kg-detail-back" to="/products">
          <ArrowLeft size={16} aria-hidden="true" /> All products
        </Link>
        {valid ? <ProductDetail key={id} id={id} /> : <h1>Product not found</h1>}
      </div>
    </div>
  )
}
