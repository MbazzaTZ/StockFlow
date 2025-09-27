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