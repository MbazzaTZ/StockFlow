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
                  <span className={`px-2 py-1 rounded text-xs ${
                    it.status === 'in-stock' ? 'bg-green-100 text-green-800' :
                    it.status === 'allocated' ? 'bg-yellow-100 text-yellow-800' :
                    'bg-gray-100 text-gray-800'
                  }`}>
                    {it.status}
                  </span>
                </td>
                <td className="p-3">
                  <span className={`px-2 py-1 rounded text-xs ${
                    it.paymentStatus === 'paid' ? 'bg-green-100 text-green-800' :
                    it.paymentStatus === 'pending' ? 'bg-yellow-100 text-yellow-800' :
                    'bg-red-100 text-red-800'
                  }`}>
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