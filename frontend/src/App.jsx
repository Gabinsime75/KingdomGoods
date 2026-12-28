import { createContext, useCallback, useEffect, useMemo, useState } from 'react'
import { Navigate, Route, Routes } from 'react-router-dom'
import { useAuth } from 'react-oidc-context'
import axios from 'axios'
import Navbar from './components/Navbar'
import CartSidebar from './components/CartSidebar'
import AuthPage from './pages/AuthPage'
import HomePage from './pages/HomePage'
import ProductsPage from './pages/ProductsPage'
import ProductDetailsPage from './pages/ProductDetailsPage'
import CartPage from './pages/CartPage'
import OrdersPage from './pages/OrdersPage'
import WishlistPage from './pages/WishlistPage'

const API_URL = import.meta.env.VITE_API_URL || ''
const COGNITO_MANAGED_LOGIN_URL =
  import.meta.env.VITE_COGNITO_MANAGED_LOGIN_URL ||
  'https://kingdomgoods-dev-941377138351.auth.us-west-2.amazoncognito.com'

export const AppContext = createContext()

function App() {
  const auth = useAuth()
  const session = auth.isAuthenticated ? auth.user : null
  const token = session?.access_token
  const user = session
    ? {
        id: session.profile.sub,
        email: session.profile.email,
        name: session.profile.name || session.profile.email,
      }
    : null

  const api = useMemo(() => axios.create({
    baseURL: API_URL,
    headers: token ? { Authorization: `Bearer ${token}` } : {},
  }), [token])

  const [cart, setCart] = useState([])
  const [wishlist, setWishlist] = useState(() => {
    const saved = localStorage.getItem('wishlist')
    return saved ? JSON.parse(saved) : []
  })
  const [cartOpen, setCartOpen] = useState(false)

  const fetchCart = useCallback(async (signal) => {
    if (!token) return

    try {
      const res = await api.get('/api/cart', { signal })
      if (!signal?.aborted) setCart(res.data || [])
    } catch {
      if (!signal?.aborted) setCart([])
    }
  }, [api, token])

  useEffect(() => {
    setCart([])
    if (!token) return

    const controller = new AbortController()
    void fetchCart(controller.signal)
    return () => controller.abort()
  }, [token, fetchCart])

  useEffect(() => {
    localStorage.setItem('wishlist', JSON.stringify(wishlist))
  }, [wishlist])

  const login = () => auth.signinRedirect()
  const register = login

  const logout = async () => {
    const url = new URL('/logout', COGNITO_MANAGED_LOGIN_URL)
    url.searchParams.set('client_id', auth.settings.client_id)
    url.searchParams.set('logout_uri', `${window.location.origin}/`)

    await auth.removeUser()
    setCart([])
    setCartOpen(false)
    window.location.assign(url.toString())
  }

  const addToCart = async (productId, quantity = 1) => {
    if (!user) return

    const res = await api.post('/api/cart', { product_id: productId, quantity })
    await fetchCart()
    setCartOpen(true)
    return res.data
  }

  const updateCartItem = async (itemId, quantity) => {
    await api.put(`/api/cart/${itemId}`, { quantity })
    await fetchCart()
  }

  const removeCartItem = async (itemId) => {
    await api.delete(`/api/cart/${itemId}`)
    await fetchCart()
  }

  const placeOrder = async () => {
    const res = await api.post('/api/orders')
    setCart([])
    return res.data
  }

  const toggleWishlist = (product) => {
    setWishlist(prev => {
      const exists = prev.find(p => p.id === product.id)
      if (exists) return prev.filter(p => p.id !== product.id)
      return [...prev, product]
    })
  }

  const cartTotal = cart.reduce((sum, item) => sum + item.product.price * item.quantity, 0)
  const cartCount = cart.reduce((sum, item) => sum + item.quantity, 0)

  if (auth.isLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary-600" />
      </div>
    )
  }

  return (
    <AppContext.Provider value={{
      user, cart, wishlist, cartTotal, cartCount, api,
      login, register, logout,
      addToCart, updateCartItem, removeCartItem, fetchCart, placeOrder,
      toggleWishlist, setCartOpen,
    }}>
      <div className="min-h-screen bg-gray-50">
        <Navbar />
        <CartSidebar open={cartOpen} onClose={() => setCartOpen(false)} />

        <main>
          <Routes>
            <Route path="/" element={<HomePage />} />
            <Route path="/products" element={<ProductsPage />} />
            <Route path="/products/:productId" element={<ProductDetailsPage />} />
            <Route path="/auth" element={user ? <Navigate to="/" /> : <AuthPage />} />
            <Route path="/auth/callback" element={<AuthPage />} />
            <Route path="/cart" element={user ? <CartPage /> : <Navigate to="/auth" />} />
            <Route path="/orders" element={user ? <OrdersPage /> : <Navigate to="/auth" />} />
            <Route path="/wishlist" element={<WishlistPage />} />
          </Routes>
        </main>
      </div>
    </AppContext.Provider>
  )
}

export default App