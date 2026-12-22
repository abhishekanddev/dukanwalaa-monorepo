
import { Order } from '@/types/api';

// Base API URL
const API_BASE_URL = import.meta.env.VITE_API_URL || 'https://api.dukanwalaa.com/api/v1';

/**
 * Downloads an invoice PDF from the server
 * @param orderId The ID of the order
 * @param thermal Whether to download thermal receipt format
 */
export async function downloadOrderInvoice(orderId: string, thermal: boolean = false): Promise<void> {
  const token = localStorage.getItem('token');
  
  if (!orderId || !token) {
    throw new Error('Order ID or authentication token not found');
  }
  
  try {
    // Format URL based on receipt type
    const url = `${API_BASE_URL}/order/${orderId}/invoice${thermal ? '?format=thermal' : ''}`;
    
    const response = await fetch(url, {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${token}`,
      },
    });
    
    if (!response.ok) {
      throw new Error(`Failed to download invoice: ${response.statusText}`);
    }
    
    // Get the blob from the response
    const blob = await response.blob();
    
    // Create a download link
    const downloadLink = document.createElement('a');
    downloadLink.href = URL.createObjectURL(blob);
    downloadLink.download = `invoice-${orderId}${thermal ? '-thermal' : ''}.pdf`;
    
    // Trigger the download
    document.body.appendChild(downloadLink);
    downloadLink.click();
    document.body.removeChild(downloadLink);
    
    // Clean up the object URL
    URL.revokeObjectURL(downloadLink.href);
    
  } catch (error) {
    console.error('Error downloading invoice:', error);
    throw error;
  }
}

/**
 * Get vendor information from localStorage cache
 */
function getVendorInfo() {
  const vendorData = localStorage.getItem('vendorData');
  if (vendorData) {
    try {
      return JSON.parse(vendorData);
    } catch (error) {
      console.error('Error parsing vendor data:', error);
    }
  }
  
  // Fallback vendor info
  return {
    name: 'DUKANWALAA MART',
    gstin: '09ABCDE1234F1Z0',
    address: 'Krishna Nagar, Hardoi'
  };
}

/**
 * Format text to fit thermal printer width (32 characters)
 */
function formatThermalLine(text: string, width: number = 32): string {
  if (text.length <= width) {
    return text.padEnd(width);
  }
  return text.substring(0, width);
}

/**
 * Center text for thermal printer
 */
function centerText(text: string, width: number = 32): string {
  if (text.length >= width) {
    return text.substring(0, width);
  }
  const padding = Math.floor((width - text.length) / 2);
  return ' '.repeat(padding) + text + ' '.repeat(width - text.length - padding);
}

/**
 * Create thermal receipt separator
 */
function thermalSeparator(char: string = '*', width: number = 32): string {
  return char.repeat(width);
}

/**
 * Generate printable HTML content for an order
 * @param order Order data
 * @param thermal Whether to use thermal receipt format
 */
export function generatePrintableOrderContent(order: Order, thermal: boolean = false): string {
  const vendorInfo = getVendorInfo();
  
  // Format order products for printing
  const productsHtml = order.products.map(product => {
    if (thermal) {
      const name = product.name.length > 20 ? product.name.substring(0, 20) : product.name;
      const qtyPrice = `${product.quantity} x ${product.discountPrice || product.price}`;
      const total = (product.quantity * Number(product.discountPrice || product.price)).toFixed(2);
      
      return `
        <div style="font-family: 'Courier New', monospace; font-size: 10px; margin-bottom: 2px;">
          <div>${formatThermalLine(name)}</div>
          <div style="display: flex; justify-content: space-between;">
            <span>${qtyPrice}</span>
            <span>₹${total}</span>
          </div>
        </div>
      `;
    } else {
      return `
        <div style="display: flex; justify-content: space-between; margin-bottom: 8px; border-bottom: 1px solid #eee; padding-bottom: 8px;">
          <div>
            <div>${product.name} (${product.quantity} × ${product.unit})</div>
          </div>
          <div style="text-align: right;">
            <div>₹${product.discountPrice || product.price}</div>
            ${product.price !== product.discountPrice ? `<div style="text-decoration: line-through; font-size: 0.8em; color: #666;">₹${product.price}</div>` : ''}
          </div>
        </div>
      `;
    }
  }).join('');

  if (thermal) {
    // Thermal receipt format - 32 characters wide
    const orderNumber = `ORD${order.id.slice(-6)}`;
    const date = new Date(order.createdAt).toLocaleDateString('en-IN', { 
      day: '2-digit',
      month: '2-digit', 
      year: '2-digit'
    }) + ' ' + new Date(order.createdAt).toLocaleTimeString('en-IN', {
      hour: '2-digit',
      minute: '2-digit'
    });

    return `
      <!DOCTYPE html>
      <html>
      <head>
        <title>Receipt #${orderNumber}</title>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
          body {
            font-family: 'Courier New', monospace;
            line-height: 1.1;
            max-width: 300px;
            margin: 0 auto;
            padding: 0.2rem;
            font-size: 8pt;
            background: white;
          }
          .thermal-line {
            margin: 1px 0;
            white-space: pre;
          }
          .center {
            text-align: center;
          }
          .separator {
            margin: 3px 0;
          }
          @media print {
            .no-print {
              display: none;
            }
            @page {
              size: 80mm auto;
              margin: 0;
            }
            body {
              font-size: 7pt;
            }
          }
        </style>
      </head>
      <body>
        <div class="thermal-line center">${thermalSeparator('*')}</div>
        <div class="thermal-line center">${centerText(vendorInfo.name)}</div>
        <div class="thermal-line center">${centerText(`GSTIN: ${vendorInfo.gstin}`)}</div>
        <div class="thermal-line center">${centerText(`Mob: ${order.mobile}`)}</div>
        <div class="thermal-line center">${centerText(`Add: ${vendorInfo.address}`)}</div>
        <div class="thermal-line center">${thermalSeparator('*')}</div>
        
        <div class="thermal-line center">${centerText(`Bill No : ${orderNumber}`)}</div>
        <div class="thermal-line center">${centerText(`Date    : ${date}`)}</div>
        <div class="thermal-line center">${centerText(`Cust    : ${order.name} (${order.mobile})`)}</div>
        <div class="thermal-line center">${thermalSeparator('*')}</div>
        
        <div class="thermal-line">${formatThermalLine('Item', 12)}${formatThermalLine('Qty', 8)}${formatThermalLine('Amt', 12)}</div>
        <div class="thermal-line">${thermalSeparator('-')}</div>
        
        ${order.products.map(product => {
          const itemName = product.name.length > 12 ? product.name.substring(0, 12) : product.name;
          const qty = product.quantity.toString();
          const amt = Number(product.discountPrice || product.price).toFixed(2);
          
          return `<div class="thermal-line">${formatThermalLine(itemName, 12)}${formatThermalLine(qty, 8)}${formatThermalLine(amt, 12)}</div>`;
        }).join('')}
        
        <div class="thermal-line">${thermalSeparator('-')}</div>
        <div class="thermal-line">${formatThermalLine('Total', 20)}${formatThermalLine(': ' + order.subTotal.toFixed(2), 12)}</div>
        <div class="thermal-line">${formatThermalLine('Discount', 20)}${formatThermalLine(': ' + order.discount.toFixed(2), 12)}</div>
        
        ${order.coupon && order.coupon.id && order.coupon.discountType !== 'free_product' ? `
        <div class="thermal-line">${formatThermalLine('Coupon', 20)}${formatThermalLine(': ' + (order.coupon.discountAmount || 0).toFixed(2), 12)}</div>
        ` : ''}
        
        <div class="thermal-line">${formatThermalLine('Tax', 20)}${formatThermalLine(': 23.50', 12)}</div>
        <div class="thermal-line">${thermalSeparator('-')}</div>
        <div class="thermal-line">${formatThermalLine('Grand Total', 20)}${formatThermalLine(': ' + order.totalAmount.toFixed(2), 12)}</div>
        <div class="thermal-line">${thermalSeparator('-')}</div>
        
        <div class="thermal-line center">${centerText('THANK YOU, VISIT AGAIN')}</div>
        <div class="thermal-line center">${thermalSeparator('*')}</div>
        
        <div class="no-print" style="text-align: center; margin-top: 1rem;">
          <button onclick="window.print()" style="padding: 0.5rem 1rem; background: #0f766e; color: white; border: none; border-radius: 0.25rem; cursor: pointer;">
            Print Thermal Receipt
          </button>
        </div>
      </body>
      </html>
    `;
  }
  
  // Standard A4 invoice format
  return `
    <!DOCTYPE html>
    <html>
    <head>
      <title>Order #${order.id.slice(-6)}</title>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <style>
        body {
          font-family: system-ui, -apple-system, sans-serif;
          line-height: 1.5;
          padding: 1rem;
          max-width: 800px;
          margin: 0 auto;
        }
        .header {
          text-align: center;
          margin-bottom: 1rem;
          padding-bottom: 1rem;
          border-bottom: 1px solid #ddd;
        }
        .vendor-info {
          text-align: center;
          margin-bottom: 1rem;
          padding: 1rem;
          background: #f9f9f9;
          border-radius: 8px;
        }
        .section {
          margin-bottom: 1.5rem;
        }
        .section-title {
          font-weight: bold;
          font-size: 1.1rem;
          margin-bottom: 0.5rem;
          color: #555;
        }
        .total-row {
          font-weight: bold;
          border-top: 1px solid #000;
          padding-top: 0.5rem;
          margin-top: 0.5rem;
        }
        @media print {
          .no-print {
            display: none;
          }
        }
      </style>
    </head>
    <body>
      <div class="vendor-info">
        <h2 style="margin: 0;">${vendorInfo.name}</h2>
        <div>GSTIN: ${vendorInfo.gstin}</div>
        <div>${vendorInfo.address}</div>
      </div>
      
      <div class="header">
        <h1 style="margin-bottom: 0.2rem;">Order #${order.id.slice(-6)}</h1>
        <div>${new Date(order.createdAt).toLocaleDateString('en-IN', { 
          day: 'numeric',
          month: 'short', 
          year: 'numeric',
          hour: '2-digit',
          minute: '2-digit'
        })}</div>
      </div>
      
      <div class="section">
        <div class="section-title">Customer Information</div>
        <div><strong>Name:</strong> ${order.name}</div>
        <div><strong>Phone:</strong> ${order.mobile}</div>
        <div><strong>Address:</strong> ${order.address}</div>
        <div><strong>Payment:</strong> ${order.cod ? 'Cash on Delivery' : 'Online Payment'}</div>
      </div>
      
      <div class="section">
        <div class="section-title">Order Details</div>
        <div>${productsHtml}</div>
        
        <div style="display: flex; justify-content: space-between; margin-top: 1rem;">
          <div>Subtotal</div>
          <div>₹${order.subTotal.toFixed(2)}</div>
        </div>
        
        <div style="display: flex; justify-content: space-between;">
          <div>Discount</div>
          <div>₹${order.discount.toFixed(2)}</div>
        </div>
        
        ${order.coupon && order.coupon.id && order.coupon.discountType !== 'free_product' ? `
        <div style="display: flex; justify-content: space-between; color: #16a34a;">
          <div>Coupon Discount (${order.coupon.code})</div>
          <div>-₹${order.coupon.discountAmount || 0}</div>
        </div>
        ` : ''}
        
        <div style="display: flex; justify-content: space-between;">
          <div>Tax</div>
          <div>₹23.50</div>
        </div>
        
        <div class="total-row" style="display: flex; justify-content: space-between;">
          <div>Grand Total</div>
          <div>₹${order.totalAmount.toFixed(2)}</div>
        </div>
      </div>
      
      <div style="text-align: center; margin-top: 2rem; border-top: 1px solid #ddd; padding-top: 1rem;">
        <p><strong>Thank you for your order!</strong></p>
        <p>Visit us again at ${vendorInfo.name}</p>
      </div>
      
      <div class="no-print" style="text-align: center; margin-top: 2rem;">
        <button onclick="window.print()" style="padding: 0.5rem 1rem; background: #0f766e; color: white; border: none; border-radius: 0.25rem; cursor: pointer;">
          Print A4 Invoice
        </button>
      </div>
    </body>
    </html>
  `;
}
