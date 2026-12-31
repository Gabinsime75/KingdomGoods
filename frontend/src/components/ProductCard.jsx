import { useContext, useState } from 'react'
import { Link } from 'react-router-dom'
import { Heart, Package, ShoppingBag, Star } from 'lucide-react'
import { AppContext } from '../App'
import { productImageUrl } from '../api/productImageUrl'
import '../storefront.css'
import '../pages/product-detail.css'

const dollars = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' })

export default function ProductCard({ product }) {
  const { user, addToCart, wishlist, toggleWishlist } = useContext(AppContext)
  const [failedImageUrl, setFailedImageUrl] = useState('')
  const imageUrl = productImageUrl(product.image_url)
  const showPhoto = imageUrl && imageUrl !== failedImageUrl
  const soldOut = product.stock_quantity === 0
  const saved = wishlist.some(item => item.id === product.id)
  const originalPrice = product.original_price > product.price

  return (
    <article className="kg-product kg-product-linked">
      <div className="kg-product-media">
        {showPhoto ? (
          <img
            src={imageUrl}
            alt={product.name}
            loading="lazy"
            decoding="async"
            onError={() => setFailedImageUrl(imageUrl)}
          />
        ) : (
          <Package size={44} strokeWidth={1.2} aria-hidden="true" />
        )}
        {product.badge && <span className="kg-product-badge">{product.badge}</span>}
        <button
          className="kg-product-save"
          type="button"
          aria-pressed={saved}
          aria-label={saved ? `Remove ${product.name} from wishlist` : `Save ${product.name} to wishlist`}
          onClick={() => toggleWishlist(product)}
        >
          <Heart size={18} fill={saved ? 'currentColor' : 'none'} aria-hidden="true" />
        </button>
      </div>
      <div className="kg-product-body">
        <div className="kg-product-meta">
          <span>{product.category}</span>
          {product.review_count > 0 && (
            <span className="kg-product-rating" aria-label={`${product.rating} stars, ${product.review_count} reviews`}>
              <Star size={13} fill="currentColor" aria-hidden="true" /> {product.rating}
            </span>
          )}
        </div>
        <h3>
          <Link className="kg-product-title-link" to={`/products/${product.id}`}>{product.name}</Link>
        </h3>
        {soldOut && <span className="kg-stock kg-stock-unavailable">Out of stock</span>}
        <div className="kg-product-bottom">
          <div className="kg-product-prices">
            <strong>{dollars.format(product.price)}</strong>
            {originalPrice && <del>{dollars.format(product.original_price)}</del>}
          </div>
          <button
            type="button"
            className="kg-product-cart"
            disabled={!user || soldOut}
            aria-label={soldOut ? 'Out of stock' : user ? `Add ${product.name} to cart` : 'Sign in to add to cart'}
            title={soldOut ? 'Out of stock' : user ? 'Add to cart' : 'Sign in to add to cart'}
            onClick={() => addToCart(product.id)}
          >
            <ShoppingBag size={18} aria-hidden="true" />
          </button>
        </div>
      </div>
    </article>
  )
}
