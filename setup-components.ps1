# StockFlow Components Setup

# 1. Create src/components/Dashboard.jsx
@'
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
'@ | Out-File -FilePath "src/components/Dashboard.jsx" -Encoding UTF8

# 2. Create src/components/HolderSummary.jsx
@'
import React, { useEffect, useState } from 'react'
import { collection, query, where, onSnapshot } from 'firebase/firestore'
import { db } from '../firebase/firebaseClient'

export default function HolderSummary({ profile }) {
  const [subordinates, setSubordinates] = useState([])

  useEffect(() => {
    if (!profile?.uid) return
    
    const q = query(collection(db, 'users'), where('parentId', '==', profile.uid))
    const unsub = onSnapshot(q, (snap) => {
      setSubordinates(snap.docs.map(d => ({ id: d.id, ...d.data() })))
    })
    return unsub
  }, [profile])

  return (
    <div className="bg-white p-4 rounded shadow">
      <h3 className="font-semibold mb-2">Team Summary</h3>
      <p className="text-sm text-gray-600 mb-3">Direct reports and their item counts</p>
      
      {subordinates.length === 0 ? (
        <div className="text-sm text-gray-500">No team members found</div>
      ) : (
        <div className="space-y-2">
          {subordinates.map(sub => (
            <div key={sub.uid} className="p-3 border rounded flex justify-between items-center">
              <div>
                <div className="font-medium">{sub.displayName || sub.email}</div>
                <div className="text-xs text-gray-500 capitalize">{sub.role}</div>
              </div>
              <span className="bg-blue-100 text-blue-800 px-2 py-1 rounded text-xs">
                {/* Item count would be calculated from inventory */}
                0 items
              </span>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}
'@ | Out-File -FilePath "src/components/HolderSummary.jsx" -Encoding UTF8

# 3. Create src/components/StockTable.jsx
@'
import React from 'react'

export default function StockTable({ items = [] }) {
  return (
    <div className="bg-white p-4 rounded shadow">
      <div className="flex justify-between items-center mb-4">
        <h3 className="font-semibold">Stock Ledger</h3>
        <span className="text-sm text-gray-500">{items.length} items</span>
      </div>
      
      <div className="overflow-x-auto">
        <table className="w-full table-auto">
          <thead>
            <tr className="text-left text-sm text-gray-500 bg-gray-50">
              <th className="p-3 border-b">Serial</th>
              <th className="p-3 border-b">Product</th>
              <th className="p-3 border-b">Holder</th>
              <th className="p-3 border-b">Status</th>
              <th className="p-3 border-b">Payment</th>
            </tr>
          </thead>
          <tbody>
            {items.map(it => (
              <tr key={it.id} className="border-b hover:bg-gray-50">
                <td className="p-3">{it.serial}</td>
                <td className="p-3">{it.productName}</td>
                <td className="p-3">{it.holderName || it.holderId}</td>
                <td className="p-3">
                  <span className={px-2 py-1 rounded text-xs }>
                    {it.status}
                  </span>
                </td>
                <td className="p-3">
                  <span className={px-2 py-1 rounded text-xs }>
                    {it.paymentStatus}
                  </span>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        
        {items.length === 0 && (
          <div className="text-center py-8 text-gray-500">
            No inventory items found
          </div>
        )}
      </div>
    </div>
  )
}
'@ | Out-File -FilePath "src/components/StockTable.jsx" -Encoding UTF8

Write-Host "Core components created. Continue with allocation components..." -ForegroundColor Yellow
