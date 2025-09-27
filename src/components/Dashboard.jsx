import React, { useEffect, useState } from 'react'
import HolderSummary from './HolderSummary'
import StockTable from './StockTable'
import { useAuth } from '../firebase/AuthContext'
import { collection, query, where, onSnapshot } from 'firebase/firestore'
import { db } from '../firebase/firebaseClient'
import AllocationPanel from './AllocationPanel'
import AllocationInbox from './AllocationInbox'
import Breadcrumbs from './Breadcrumbs'
import Link from 'next/link'

export default function Dashboard({ profile }) {
  const { user, notifications, loading } = useAuth()
  const [items, setItems] = useState([])

  useEffect(() => {
    if (!profile) return
    
    let q
    if (profile.role === 'manager') {
      q = collection(db, 'inventory')
    } else {
      q = query(collection(db, 'inventory'), where('holderId', '==', profile.uid))
    }

    const unsub = onSnapshot(q, (snap) => {
      setItems(snap.docs.map(d => ({ id: d.id, ...d.data() })))
    })
    return unsub
  }, [profile])

  if (loading) return <div className="p-6 text-center">Loading...</div>

  const breadcrumbs = [{ label: 'Dashboard' }]

  return (
    <div>
      <Breadcrumbs path={breadcrumbs} />
      
      {/* Admin Quick Actions */}
      {(profile?.role === 'manager' || profile?.role === 'warehouse') && (
        <div className="mb-6 p-4 bg-blue-50 rounded-lg">
          <h3 className="font-semibold mb-2">Quick Actions</h3>
          <div className="flex gap-2">
            <Link href="/admin/add-warehouse" className="bg-blue-600 text-white px-3 py-2 rounded text-sm">
              Create User
            </Link>
            <Link href="/admin/excel-upload" className="bg-green-600 text-white px-3 py-2 rounded text-sm">
              Bulk Upload
            </Link>
          </div>
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
        <div className="lg:col-span-1 space-y-4">
          <HolderSummary profile={profile} />
          <AllocationInbox />
          
          {/* Notifications Panel */}
          <div className="bg-white p-4 rounded shadow">
            <h4 className="font-semibold mb-2">Notifications</h4>
            {notifications.length === 0 ? (
              <div className="text-sm text-gray-500">No new notifications</div>
            ) : (
              notifications.map(n => (
                <div key={n.id} className="p-2 border rounded mb-2">
                  <div className="text-sm">{n.message}</div>
                  <div className="text-xs text-gray-400 mt-1">
                    {new Date(n.createdAt?.toDate()).toLocaleDateString()}
                  </div>
                </div>
              ))
            )}
          </div>
        </div>
        
        <div className="lg:col-span-3 space-y-4">
          <AllocationPanel profile={profile} />
          <StockTable items={items} />
        </div>
      </div>
    </div>
  )
}