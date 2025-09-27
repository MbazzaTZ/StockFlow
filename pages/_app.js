import '../styles/globals.css'
import { FirebaseAuthProvider } from '../src/firebase/AuthContext'
import { ToastProvider } from '../src/components/ToastContext'

export default function App({ Component, pageProps }) {
  return (
    <FirebaseAuthProvider>
      <ToastProvider>
        <Component {...pageProps} />
      </ToastProvider>
    </FirebaseAuthProvider>
  )
}