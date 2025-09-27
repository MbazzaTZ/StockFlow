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
                0 items
              </span>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}