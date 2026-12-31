import { useContext, useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { ArrowDown, ArrowRight, BookOpen, Gift, PenLine, Shirt } from 'lucide-react'
import { AppContext } from '../App'
import ProductCard from '../components/ProductCard'
import { listProducts } from '../api/catalog'
import { productImageUrl } from '../api/productImageUrl'
import '../storefront.css'

const bibles = 'Bibles'
const puritanBooks = 'Puritan Book Collection'

const collections = [
  { name: bibles, detail: 'Study, reference, and large-print editions', icon: BookOpen },
  { name: 'Devotionals', detail: 'Daily readings and family worship', icon: BookOpen },
  { name: 'Prayer Journals', detail: 'Space for prayer and reflection', icon: PenLine },
  { name: 'Writing Supplies', detail: 'Pens, highlighters, and page markers', icon: PenLine },
  { name: 'Apparel', detail: 'Shirts, sweatshirts, and caps', icon: Shirt },
  { name: 'Gifts', detail: 'Small gifts for meaningful occasions', icon: Gift },
  { name: 'Home Décor', detail: 'Scripture art, plaques, and crosses', icon: Gift },
  { name: puritanBooks, detail: 'Classic works on prayer and Christian life', icon: BookOpen },
]

const departments = [
  'Electronics', 'Clothing', 'Accessories', 'Food & Drinks', 'Sports',
  'Home & Living', 'Audio', 'Wearables', 'Tech',
]

function collectionPath(name) {
  return `/products?category=${encodeURIComponent(name)}`
}

function FeaturedShelf({ title, products, loading, children }) {
  return (
    <section id="reading-room" className="kg-section kg-shell" aria-labelledby="reading-room-title">
      <div className="kg-section-heading">
        <div>
          <h2 id="reading-room-title">{title}</h2>
          {children}
        </div>
        <Link className="kg-text-link" to={collectionPath(title)}>
          Browse the collection <ArrowRight size={16} aria-hidden="true" />
        </Link>
      </div>
      {loading && <p className="kg-status" role="status">Loading books…</p>}
      {products.length > 0 && (
        <div className="kg-shelf">
          {products.map(product => <ProductCard key={product.id} product={product} />)}
        </div>
      )}
    </section>
  )
}

export default function HomePage() {
  const { api } = useContext(AppContext)
  const [featured, setFeatured] = useState({ bible: null, books: [], loading: true })
  const bible = featured.bible

  useEffect(() => {
    const request = new AbortController()
    const load = category => listProducts(api, { category }, request.signal)
    Promise.allSettled([load(bibles), load(puritanBooks)]).then(([bibleResult, bookResult]) => {
      if (request.signal.aborted) return
      const bibleRows = bibleResult.status === 'fulfilled' ? bibleResult.value : []
      const bookRows = bookResult.status === 'fulfilled' ? bookResult.value : []
      const picturedBibles = bibleRows.filter(product => product.image_url)
      setFeatured({
        bible: picturedBibles.find(product => product.name.includes('Caramel')) || picturedBibles[0] || null,
        books: bookRows.slice(0, 4),
        loading: false,
      })
    })
    return () => request.abort()
  }, [api])

  return (
    <div className="kg-storefront">
      <section className="kg-hero" aria-labelledby="kg-hero-heading">
        <div className="kg-shell kg-hero-layout">
          <div className="kg-hero-copy">
            <h1 id="kg-hero-heading">Rooted in Scripture</h1>
            <p>Bibles, study tools, classics &amp; much more.</p>
            <div className="kg-hero-actions">
              <Link className="kg-button kg-button-primary" to={collectionPath(bibles)}>
                Shop Bibles <ArrowRight size={17} aria-hidden="true" />
              </Link>
              <a className="kg-text-link" href="#collections">
                Browse collections <ArrowDown size={16} aria-hidden="true" />
              </a>
            </div>
          </div>
          <Link className="kg-hero-cover" to={collectionPath(bibles)}>
            {bible ? (
              <figure>
                <img src={productImageUrl(bible.image_url)} alt="" />
                <figcaption>
                  <span>{bible.name}</span>
                  <ArrowRight size={17} aria-hidden="true" />
                </figcaption>
              </figure>
            ) : (
              <span className="kg-hero-placeholder">
                <BookOpen size={52} strokeWidth={1.25} aria-hidden="true" />
                Explore Bibles
              </span>
            )}
          </Link>
        </div>
      </section>

      <section id="collections" className="kg-section kg-shell" aria-labelledby="collections-title">
        <div className="kg-section-heading">
          <h2 id="collections-title">Shop by collection</h2>
          <Link className="kg-text-link" to="/products">View all products <ArrowRight size={16} aria-hidden="true" /></Link>
        </div>
        <ul className="kg-collections">
          {collections.map(({ name, detail, icon: Icon }) => (
            <li key={name}>
              <Link to={collectionPath(name)}>
                <span className="kg-collection-icon"><Icon size={20} strokeWidth={1.6} aria-hidden="true" /></span>
                <span><strong>{name}</strong><small>{detail}</small></span>
                <ArrowRight className="kg-collection-arrow" size={17} aria-hidden="true" />
              </Link>
            </li>
          ))}
        </ul>
      </section>

      <FeaturedShelf title={puritanBooks} products={featured.books} loading={featured.loading}>
        <p>Classic works on prayer, Christian doctrine, and spiritual growth.</p>
      </FeaturedShelf>

      <section className="kg-section kg-shell kg-departments" aria-labelledby="departments-title">
        <h2 id="departments-title">More departments</h2>
        <ul>
          {departments.map(name => <li key={name}><Link to={collectionPath(name)}>{name}</Link></li>)}
        </ul>
      </section>

      <footer className="kg-footer">
        <div className="kg-shell kg-footer-layout">
          <Link to="/" className="kg-wordmark">KingdomGoods</Link>
          <nav aria-label="Footer">
            <Link to="/products">Shop all</Link>
            <Link to={collectionPath(bibles)}>Bibles</Link>
            <Link to={collectionPath(puritanBooks)}>Puritan books</Link>
            <Link to={collectionPath('Gifts')}>Gifts</Link>
          </nav>
        </div>
      </footer>
    </div>
  )
}
