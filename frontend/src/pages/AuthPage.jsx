import { useState } from 'react'
import { AlertCircle, ArrowRight, Store } from 'lucide-react'
import { useAuth } from 'react-oidc-context'

export default function AuthPage() {
  const auth = useAuth()
  const [redirectFailed, setRedirectFailed] = useState(false)
  const busy = auth.isLoading || Boolean(auth.activeNavigator)

  const handleSignIn = async () => {
    setRedirectFailed(false)

    try {
      await auth.signinRedirect()
    } catch {
      setRedirectFailed(true)
    }
  }

  return (
    <div className="min-h-[calc(100vh-4rem)] flex items-center justify-center px-4 py-12 hero-pattern">
      <div className="w-full max-w-md animate-fade-in-up">
        <div className="text-center mb-8">
          <div className="w-14 h-14 bg-gradient-to-br from-primary-600 to-purple-600 rounded-2xl flex items-center justify-center mx-auto mb-4 shadow-xl shadow-primary-600/20">
            <Store size={24} className="text-white" aria-hidden="true" />
          </div>
          <h1 className="text-3xl font-display font-bold text-gray-900">
            Sign in to KingdomGoods
          </h1>
          <p className="text-gray-500 mt-2">
            Sign in to access your cart and orders.
          </p>
        </div>

        <div className="bg-white rounded-2xl shadow-xl shadow-gray-900/5 border border-gray-100 p-8">
          {(redirectFailed || auth.error) && (
            <div
              role="alert"
              className="flex items-center space-x-2 bg-red-50 text-red-600 px-4 py-3 rounded-xl mb-6 text-sm border border-red-100"
            >
              <AlertCircle size={16} aria-hidden="true" />
              <span>Sign-in failed. Please try again.</span>
            </div>
          )}

          <button
            type="button"
            disabled={busy}
            onClick={handleSignIn}
            className="w-full bg-gradient-to-r from-primary-600 to-purple-600 text-white py-3.5 rounded-xl font-semibold flex items-center justify-center space-x-2 disabled:opacity-60"
          >
            <span>{busy ? 'Please wait…' : 'Continue to sign in'}</span>
            {!busy && <ArrowRight size={18} aria-hidden="true" />}
          </button>
        </div>
      </div>
    </div>
  )
}