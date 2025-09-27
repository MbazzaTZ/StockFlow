# StockFlow Setup Script
Write-Host "Setting up StockFlow application..." -ForegroundColor Green

# 1. Create package.json
@'
{
  "name": "stockflow",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint",
    "functions": "cd functions && npm run dev"
  },
  "dependencies": {
    "firebase": "^10.0.0",
    "next": "13.5.6",
    "react": "18.2.0",
    "react-dom": "18.2.0",
    "axios": "^1.4.0",
    "js-cookie": "^3.0.5",
    "clsx": "^1.2.1",
    "xlsx": "^0.18.5"
  },
  "devDependencies": {
    "autoprefixer": "^10.4.0",
    "postcss": "^8.4.0",
    "tailwindcss": "^3.0.0"
  }
}
'@ | Out-File -FilePath "package.json" -Encoding UTF8

# 2. Create tailwind.config.js
@'
/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./pages/**/*.{js,ts,jsx,tsx}",
    "./src/components/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
'@ | Out-File -FilePath "tailwind.config.js" -Encoding UTF8

# 3. Create next.config.js
@'
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  swcMinify: true,
}

module.exports = nextConfig
'@ | Out-File -FilePath "next.config.js" -Encoding UTF8

# 4. Create pages/_app.js
@'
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
'@ | Out-File -FilePath "pages/_app.js" -Encoding UTF8

# 5. Create pages/index.js
@'
import React from 'react'
import Dashboard from '../src/components/Dashboard'
import { useAuth } from '../src/firebase/AuthContext'

export default function Home() {
  const { user, profile } = useAuth()
  return (
    <div className="min-h-screen bg-gray-50">
      <header className="p-4 bg-white shadow">
        <div className="container mx-auto flex justify-between items-center">
          <h1 className="text-xl font-semibold">StockFlow</h1>
          <div className="flex items-center gap-4">
            <span>{user ? user.email : 'Not signed in'}</span>
            {profile && <span className="bg-blue-100 text-blue-800 px-2 py-1 rounded text-sm">Role: {profile.role}</span>}
          </div>
        </div>
      </header>
      <main className="container mx-auto p-6">
        <Dashboard profile={profile} />
      </main>
    </div>
  )
}
'@ | Out-File -FilePath "pages/index.js" -Encoding UTF8

# 6. Create pages/admin/add-warehouse.js
@'
import React from 'react'
import AddWarehouseForm from '../../src/components/AddWarehouseForm'
import { useAuth } from '../../src/firebase/AuthContext'
import Breadcrumbs from '../../src/components/Breadcrumbs'
import Link from 'next/link'

export default function AddWarehousePage() {
  const { profile } = useAuth()
  
  if (!profile) return <div className="p-6">Loading...</div>
  if (profile.role !== 'manager' && profile.role !== 'warehouse') 
    return <div className="p-6">Access denied — managers or warehouses only.</div>

  const breadcrumbs = [
    { label: 'Home', onClick: () => window.location.href = '/' },
    { label: 'Create User' }
  ]

  return (
    <div className="container mx-auto p-6">
      <Breadcrumbs path={breadcrumbs} />
      <h2 className="text-2xl mb-4">
        {profile.role === 'manager' ? 'Create Warehouse' : 'Create Team Leader'}
      </h2>
      <AddWarehouseForm parentRole={profile.role} />
    </div>
  )
}
'@ | Out-File -FilePath "pages/admin/add-warehouse.js" -Encoding UTF8

# 7. Create pages/admin/excel-upload.js
@'
import React from 'react'
import ExcelUpload from '../../src/components/ExcelUpload'
import { useAuth } from '../../src/firebase/AuthContext'
import Breadcrumbs from '../../src/components/Breadcrumbs'

export default function ExcelPage() {
  const { profile } = useAuth()
  
  if (!profile) return <div className="p-6">Loading...</div>
  if (profile.role !== 'manager' && profile.role !== 'warehouse') 
    return <div className="p-6">Access denied — manager/warehouse only.</div>

  const breadcrumbs = [
    { label: 'Home', onClick: () => window.location.href = '/' },
    { label: 'Bulk Upload' }
  ]

  return (
    <div className="container mx-auto p-6">
      <Breadcrumbs path={breadcrumbs} />
      <h2 className="text-2xl mb-4">Bulk Inventory Upload</h2>
      <ExcelUpload />
    </div>
  )
}
'@ | Out-File -FilePath "pages/admin/excel-upload.js" -Encoding UTF8

# 8. Create src/firebase/firebaseClient.js
@'
import { initializeApp, getApps, getApp } from 'firebase/app'
import { getAuth } from 'firebase/auth'
import { getFirestore } from 'firebase/firestore'
import { getFunctions } from 'firebase/functions'

const firebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
  authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
  storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID,
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID,
}

const app = !getApps().length ? initializeApp(firebaseConfig) : getApp()
export const auth = getAuth(app)
export const db = getFirestore(app)
export const functions = getFunctions(app)
export default app
'@ | Out-File -FilePath "src/firebase/firebaseClient.js" -Encoding UTF8

# 9. Create src/firebase/AuthContext.js
@'
import React, { createContext, useContext, useEffect, useState } from 'react'
import { onAuthStateChanged, signOut } from 'firebase/auth'
import { auth, db } from './firebaseClient'
import { doc, getDoc, collection, query, where, onSnapshot } from 'firebase/firestore'

const AuthContext = createContext({ user: null, profile: null, notifications: [] })

export function FirebaseAuthProvider({ children }) {
  const [user, setUser] = useState(null)
  const [profile, setProfile] = useState(null)
  const [notifications, setNotifications] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (u) => {
      setUser(u)
      if (u) {
        const ref = doc(db, 'users', u.uid)
        const snap = await getDoc(ref)
        const data = snap.exists() ? snap.data() : null
        setProfile(data)

        // Subscribe to in-app notifications for this user
        const q = query(collection(db, 'notifications'), where('to', '==', u.uid), where('seen', '==', false))
        const unsubNotifications = onSnapshot(q, snap => {
          setNotifications(snap.docs.map(d => ({ id: d.id, ...d.data() })))
        })

        setLoading(false)
        return unsubNotifications
      } else {
        setProfile(null)
        setNotifications([])
        setLoading(false)
      }
    })

    return unsubscribe
  }, [])

  const logout = () => signOut(auth)

  return (
    <AuthContext.Provider value={{ user, profile, notifications, loading, logout }}>
      {children}
    </AuthContext.Provider>
  )
}

export const useAuth = () => useContext(AuthContext)
'@ | Out-File -FilePath "src/firebase/AuthContext.js" -Encoding UTF8

# 10. Create src/components/ToastContext.jsx
@'
import React, { createContext, useContext, useState } from 'react'

const ToastContext = createContext(null)
export const useToast = () => useContext(ToastContext)

export function ToastProvider({ children }) {
  const [toasts, setToasts] = useState([])
  
  const push = (message, type = 'info', ttl = 4000) => {
    const id = Date.now() + Math.random()
    setToasts(t => [...t, { id, message, type }])
    setTimeout(() => setToasts(t => t.filter(x => x.id !== id)), ttl)
  }
  
  const value = { push }

  return (
    <ToastContext.Provider value={value}>
      {children}
      <div className="fixed bottom-4 right-4 flex flex-col gap-2 z-50">
        {toasts.map(t => (
          <div key={t.id} className={p-3 rounded shadow-lg min-w-64 max-w-sm }>
            <div className="font-medium">{t.type.toUpperCase()}</div>
            <div className="text-sm">{t.message}</div>
          </div>
        ))}
      </div>
    </ToastContext.Provider>
  )
}
'@ | Out-File -FilePath "src/components/ToastContext.jsx" -Encoding UTF8

# Continue creating the remaining files...
Write-Host "Basic structure created. Continue with component files..." -ForegroundColor Yellow
