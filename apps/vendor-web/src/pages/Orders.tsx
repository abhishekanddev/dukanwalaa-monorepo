import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { getOrders, updateOrderStatus } from '../lib/api';
import { Card, CardHeader, CardTitle, CardContent, CardFooter } from '../components/ui/card';
import { Button } from '../components/ui/button';
import { useToast as useShadcnToast } from '../components/ui/use-toast';
import { Receipt, MapPin, Phone, ShoppingBag, Clock, User, Check, X, PackageCheck, XCircle, Printer } from 'lucide-react';
import type { Order } from '../types/api';
import { Link } from 'react-router-dom';
import { RejectOrderDialog } from '../components/RejectOrderDialog';
import { ScrollArea, ScrollBar } from '../components/ui/scroll-area';
import { Separator } from '../components/ui/separator';
import { downloadOrderInvoice } from '@/lib/receipt-utils';
import { toast } from 'sonner';
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from '../components/ui/alert-dialog';

const orderStatuses = [
  { value: 'AWAITING_CONFIRMATION', label: 'New', icon: ShoppingBag },
  { value: 'IN_PROGRESS', label: 'In Progress', icon: Clock },
  { value: 'OUT_FOR_DELIVERY', label: 'Delivery', icon: PackageCheck },
  { value: 'COMPLETED', label: 'Complete', icon: Check },
  { value: 'REJECTED', label: 'Reject', icon: X },
  { value: 'CANCELLED', label: 'Cancel', icon: XCircle },
];

const formatOrderTime = (timestamp: number) => {
  return new Date(timestamp).toLocaleString('en-US', {
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: true
  }).toLowerCase();
};

export default function Orders() {
  const [status, setStatus] = useState('AWAITING_CONFIRMATION');
  const [rejectDialogOpen, setRejectDialogOpen] = useState(false);
  const [confirmDialogOpen, setConfirmDialogOpen] = useState(false);
  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(null);
  const [pendingAction, setPendingAction] = useState<{ status: string, title: string } | null>(null);
  const { toast: shadcnToast } = useShadcnToast();
  const queryClient = useQueryClient();
  
  const { data: ordersData, isLoading } = useQuery({
    queryKey: ['orders', status],
    queryFn: () => getOrders(status),
    meta: {
      onSettled: (_, error) => {
        if (error) {
          shadcnToast({
            variant: "destructive",
            description: "Failed to fetch orders."
          });
        }
      }
    }
  });

  // Log the ordersData to check its structure
  console.log('Orders Data:', ordersData);

  // Safely extract orders array
  const orders = ordersData?.data?.data || [];

  const updateOrderMutation = useMutation({
    mutationFn: ({ orderId, newStatus, reason }: { orderId: string; newStatus: string; reason?: string }) =>
      updateOrderStatus(orderId, newStatus, reason),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['orders'] });
      shadcnToast({
        description: "Order status updated successfully"
      });
    },
    onError: () => {
      shadcnToast({
        variant: "destructive",
        description: "Failed to update order status"
      });
    }
  });

  const handleOrderAction = (orderId: string, newStatus: string) => {
    setSelectedOrderId(orderId);
    
    if (newStatus === 'REJECTED') {
      setRejectDialogOpen(true);
      return;
    }

    const actionTitles = {
      'IN_PROGRESS': 'Accept Order',
      'OUT_FOR_DELIVERY': 'Mark as Out for Delivery',
      'COMPLETED': 'Complete Order',
      'CANCELLED': 'Cancel Order'
    };

    setPendingAction({ status: newStatus, title: actionTitles[newStatus as keyof typeof actionTitles] });
    setConfirmDialogOpen(true);
  };

  const handleConfirmAction = () => {
    if (selectedOrderId && pendingAction) {
      updateOrderMutation.mutate({ 
        orderId: selectedOrderId, 
        newStatus: pendingAction.status 
      });
    }
    setConfirmDialogOpen(false);
    setPendingAction(null);
  };

  const handleRejectConfirm = (reason: string) => {
    if (selectedOrderId) {
      updateOrderMutation.mutate({ 
        orderId: selectedOrderId, 
        newStatus: 'REJECTED',
        reason 
      });
    }
    setRejectDialogOpen(false);
  };

  // Handle receipt download
  const handleDownloadReceipt = async (orderId: string, thermal: boolean = false) => {
    try {
      toast.promise(
        downloadOrderInvoice(orderId, thermal),
        {
          loading: `Preparing ${thermal ? 'thermal' : 'standard'} receipt...`,
          success: `Receipt downloaded successfully!`,
          error: `Failed to download receipt. Please try again.`
        }
      );
    } catch (error) {
      console.error('Error downloading receipt:', error);
    }
  };

  // Handle print functionality
  const handlePrintOrder = (order: Order) => {
    const printWindow = window.open('', '_blank');
    if (!printWindow) {
      shadcnToast({
        variant: "destructive",
        description: "Pop-up blocked. Please allow pop-ups to print orders."
      });
      return;
    }

    // Format order products for printing
    const productsHtml = order.products.map(product => `
      <div style="display: flex; justify-content: space-between; margin-bottom: 8px; border-bottom: 1px solid #eee; padding-bottom: 8px;">
        <div>
          <div>${product.name} (${product.quantity} × ${product.unit})</div>
        </div>
        <div style="text-align: right;">
          <div>₹${product.discountPrice || product.price}</div>
          ${product.price !== product.discountPrice ? `<div style="text-decoration: line-through; font-size: 0.8em; color: #666;">₹${product.price}</div>` : ''}
        </div>
      </div>
    `).join('');

    const printContent = `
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
          
          <div class="total-row" style="display: flex; justify-content: space-between;">
            <div>Total</div>
            <div>₹${order.totalAmount.toFixed(2)}</div>
          </div>
        </div>
        
        <div class="no-print" style="text-align: center; margin-top: 2rem;">
          <button onclick="window.print()" style="padding: 0.5rem 1rem; background: #0f766e; color: white; border: none; border-radius: 0.25rem; cursor: pointer;">
            Print Order
          </button>
        </div>
      </body>
      </html>
    `;
    
    printWindow.document.open();
    printWindow.document.write(printContent);
    printWindow.document.close();
    
    // Give the browser a moment to process the document before printing
    setTimeout(() => {
      printWindow.print();
    }, 500);
  };

  const renderOrderActions = (order: Order) => {
    switch (order.orderStatus) {
      case 'AWAITING_CONFIRMATION':
        return (
          <div className="flex flex-wrap gap-2">
            <Button
              size="sm"
              className="bg-success hover:bg-success/90"
              onClick={() => handleOrderAction(order.id, 'IN_PROGRESS')}
              disabled={updateOrderMutation.isPending}
            >
              <Check className="mr-1 h-4 w-4" />
              Accept Order
            </Button>
            <Button
              size="sm"
              variant="destructive"
              onClick={() => handleOrderAction(order.id, 'REJECTED')}
              disabled={updateOrderMutation.isPending}
            >
              <X className="mr-1 h-4 w-4" />
              Reject
            </Button>
          </div>
        );
      case 'IN_PROGRESS':
        return (
          <div className="flex flex-wrap gap-2">
            <Button
              size="sm"
              onClick={() => handleOrderAction(order.id, 'OUT_FOR_DELIVERY')}
              disabled={updateOrderMutation.isPending}
            >
              <PackageCheck className="mr-1 h-4 w-4" />
              Out for Delivery
            </Button>
            <Button
              size="sm"
              variant="destructive"
              onClick={() => handleOrderAction(order.id, 'CANCELLED')}
              disabled={updateOrderMutation.isPending}
            >
              <XCircle className="mr-1 h-4 w-4" />
              Cancel
            </Button>
          </div>
        );
      case 'OUT_FOR_DELIVERY':
        return (
          <Button
            size="sm"
            className="bg-success hover:bg-success/90"
            onClick={() => handleOrderAction(order.id, 'COMPLETED')}
            disabled={updateOrderMutation.isPending}
          >
            <Check className="mr-1 h-4 w-4" />
            Complete
          </Button>
        );
      default:
        return null;
    }
  };

  return (
    <div className="container mx-auto p-4">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold">Orders</h1>
      </div>

      <ScrollArea className="w-full whitespace-nowrap mb-6">
        <div className="flex space-x-2 p-1">
          {orderStatuses.map((orderStatus) => {
            const Icon = orderStatus.icon;
            return (
              <Button
                key={orderStatus.value}
                variant={status === orderStatus.value ? "default" : "outline"}
                className="rounded-full"
                onClick={() => setStatus(orderStatus.value)}
              >
                <Icon className="mr-2 h-4 w-4" />
                {orderStatus.label}
              </Button>
            );
          })}
        </div>
        <ScrollBar orientation="horizontal" />
      </ScrollArea>

      {isLoading ? (
        <div className="flex items-center justify-center h-64">
          <p>Loading orders...</p>
        </div>
      ) : (
        <div className="grid gap-4">
          {orders.length === 0 ? (
            <div className="flex flex-col items-center justify-center p-10 bg-background border border-dashed rounded-lg">
              <ShoppingBag className="w-12 h-12 text-muted-foreground mb-4" />
              <h3 className="text-lg font-semibold mb-2">No Orders Found</h3>
              <p className="text-muted-foreground text-center">
                There are no {status.toLowerCase().replace('_', ' ')} orders at the moment.
              </p>
            </div>
          ) : (
            orders.map((order) => (
              <Card key={order.id} className="relative overflow-hidden">
                <div className="absolute top-0 left-0 w-1 h-full bg-primary" />
                <CardHeader>
                  <CardTitle className="flex justify-between items-center text-base">
                    <div className="flex items-center gap-2">
                      <ShoppingBag className="h-5 w-5 text-muted-foreground" />
                      <span>Order #{order.id.slice(-6)}</span>
                    </div>
                    <div className="flex items-center gap-4">
                      <span className="text-sm text-muted-foreground flex items-center">
                        <Clock className="h-4 w-4 mr-1" />
                        {formatOrderTime(order.createdAt)}
                      </span>
                      <span className="font-bold">₹{order.totalAmount}</span>
                    </div>
                  </CardTitle>
                </CardHeader>
                <CardContent>
                  <div className="grid gap-4">
                    <div className="flex items-start gap-4">
                      <User className="h-5 w-5 text-muted-foreground mt-1" />
                      <div>
                        <p className="font-medium">{order.name}</p>
                        <div className="flex items-center gap-2 text-sm text-muted-foreground">
                          <Phone className="h-4 w-4" />
                          <a href={`tel:${order.mobile}`}>{order.mobile}</a>
                        </div>
                      </div>
                    </div>
                    <div className="flex items-start gap-4">
                      <MapPin className="h-5 w-5 text-muted-foreground mt-1" />
                      <p className="text-sm text-muted-foreground">{order.address}</p>
                    </div>
                    <div className="grid gap-2">
                      <div className="text-sm text-muted-foreground">
                        {order.products.length} items
                      </div>
                      <div className="flex flex-wrap gap-2">
                        {order.products.map((product) => (
                          <img
                            key={product.id}
                            src={product.image || '/placeholder.svg'}
                            alt={product.name}
                            className="h-16 w-16 object-cover rounded-md"
                          />
                        ))}
                      </div>
                    </div>
                  </div>
                </CardContent>
                <Separator />
                <CardFooter className="flex justify-between items-center py-4">
                  <div className="flex gap-2">
                    <Button variant="outline" size="sm" asChild>
                      <a
                        href={`https://www.google.com/maps/search/?api=1&query=${order.latitude},${order.longitude}`}
                        target="_blank"
                        rel="noopener noreferrer"
                      >
                        <MapPin className="h-4 w-4 mr-1" />
                        Map
                      </a>
                    </Button>
                    <Button 
                      variant="outline" 
                      size="sm"
                      onClick={() => handleDownloadReceipt(order.id)}
                    >
                      <Receipt className="h-4 w-4 mr-1" />
                      Receipt
                    </Button>
                    <Button 
                      variant="outline" 
                      size="sm"
                      onClick={() => handlePrintOrder(order)}
                    >
                      <Printer className="h-4 w-4 mr-1" />
                      Print
                    </Button>
                    <Button variant="outline" size="sm" asChild>
                      <Link to={`/orders/${order.id}`}>
                        Details
                      </Link>
                    </Button>
                  </div>
                  {renderOrderActions(order)}
                </CardFooter>
              </Card>
            ))
          )}
        </div>
      )}

      <RejectOrderDialog
        open={rejectDialogOpen}
        onOpenChange={setRejectDialogOpen}
        onConfirm={handleRejectConfirm}
      />

      <AlertDialog open={confirmDialogOpen} onOpenChange={setConfirmDialogOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{pendingAction?.title}</AlertDialogTitle>
            <AlertDialogDescription>
              Are you sure you want to proceed with this action? This cannot be undone.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancel</AlertDialogCancel>
            <AlertDialogAction onClick={handleConfirmAction}>Continue</AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
