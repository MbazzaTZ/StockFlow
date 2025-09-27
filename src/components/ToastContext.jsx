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
          <div key={t.id} className={`p-3 rounded shadow-lg min-w-64 max-w-sm ${
            t.type === 'error' ? 'bg-red-600 text-white' : 
            t.type === 'success' ? 'bg-green-600 text-white' : 
            'bg-gray-800 text-white'
          }`}>
            <div className="font-medium">{t.type.toUpperCase()}</div>
            <div className="text-sm">{t.message}</div>
          </div>
        ))}
      </div>
    </ToastContext.Provider>
  )
}