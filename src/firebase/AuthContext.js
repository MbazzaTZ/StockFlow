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