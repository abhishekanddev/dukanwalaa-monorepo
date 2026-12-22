import { useParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { getOrderDetails } from '@/lib/api';
import { Card, CardHeader, CardTitle, CardContent } from '@/components/ui/card';
import { useToast } from '@/components/ui/use-toast';
import { Badge } from '@/components/ui/badge';
import { MapPin, Gift, FileText, Receipt, Printer } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { downloadOrderInvoice, generatePrintableOrderContent } from '@/lib/receipt-utils';
import { toast } from 'sonner';
import { useState } from 'react';

export default function OrderDetail() {
  const { id } = useParams<{ id: string }>();
  const { toast: uiToast } = useToast();
  const [isPrinting, setIsPrinting] = useState(false);

  const { data: orderData, isLoading } = useQuery({
    queryKey: ['order', id],
    queryFn: () => getOrderDetails(id!),
    meta: {
      onSettled: (_, error) => {
        if (error) {
          uiToast({
            variant: "destructive",
            description: "Failed to fetch order details."
          });
        }
      }
    }
  });

  const handleDownloadReceipt = async (thermal: boolean = false) => {
    if (!id) return;
    
    try {
      toast.promise(downloadOrderInvoice(id, thermal), {
        loading: `Preparing ${thermal ? 'thermal' : 'standard'} receipt...`,
        success: `Receipt downloaded successfully!`,
        error: `Failed to download receipt. Please try again.`
      });
    } catch (error) {
      console.error('Error downloading receipt:', error);
    }
  };

  const handlePrintOrder = (thermal: boolean = false) => {
    if (!orderData?.data) return;
    
    setIsPrinting(true);
    const order = orderData.data;
    
    const printWindow = window.open('', '_blank');
    if (!printWindow) {
      toast.error("Pop-up blocked. Please allow pop-ups to print orders.");
      setIsPrinting(false);
      return;
    }

    const printContent = generatePrintableOrderContent(order, thermal);
    
    printWindow.document.open();
    printWindow.document.write(printContent);
    printWindow.document.close();
    
    // Give the browser a moment to process the document before printing
    setTimeout(() => {
      printWindow.print();
      setIsPrinting(false);
    }, 500);
  };

  if (isLoading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin h-8 w-8 border-4 border-primary border-t-transparent rounded-full"></div>
      </div>
    );
  }

  const order = orderData?.data;
  const hasCoupon = order?.coupon && order.coupon.id;

  // Function to render coupon details based on type
  const renderCouponDetails = () => {
    if (!hasCoupon) return null;
    
    const { coupon } = order;
    
    let couponDescription = "";
    let badgeVariant: "default" | "secondary" | "destructive" | "outline" | "success" = "default";
    
    switch (coupon.discountType) {
      case "fixed":
        couponDescription = `₹${coupon.discountValue} off`;
        badgeVariant = "success";
        break;
      case "percentage":
        couponDescription = `${coupon.discountValue}% off`;
        badgeVariant = "secondary";
        break;
      case "free_product":
        couponDescription = `Free ${coupon.rewardProductName || "product"}`;
        badgeVariant = "outline";
        break;
      default:
        couponDescription = "Discount applied";
    }
    
    return (
      <div className="mt-4 pt-4 border-t">
        <h3 className="text-sm font-medium mb-2">Applied Coupon</h3>
        <div className="flex items-center gap-2">
          <Badge variant={badgeVariant}>{coupon.code}</Badge>
          <span className="text-sm text-muted-foreground">{couponDescription}</span>
        </div>
        {coupon.description && (
          <p className="text-xs text-muted-foreground mt-1">{coupon.description}</p>
        )}

        {/* Render free product details if applicable */}
        {coupon.discountType === "free_product" && coupon.rewardProductId && (
          <div className="mt-3 p-3 bg-muted rounded-md flex items-center gap-3">
            <Gift className="w-5 h-5 text-primary" />
            <div className="flex-1">
              <h4 className="text-sm font-medium">Free Product</h4>
              <p className="text-xs text-muted-foreground">{coupon.rewardProductName || "Product"}</p>
            </div>
            {coupon.rewardProductImage && (
              <img 
                src={coupon.rewardProductImage} 
                alt={coupon.rewardProductName || "Free product"} 
                className="w-12 h-12 object-cover rounded-md" 
              />
            )}
          </div>
        )}
      </div>
    );
  };
  
  // Function to determine if coupon discount should be shown in bill
  const shouldShowCouponDiscount = () => {
    return hasCoupon && order.coupon.discountType !== 'free_product';
  };

  return (
    <div className="container mx-auto p-6">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold">Order #{id?.slice(-6)}</h1>
        <div className="flex gap-2">
          <Button 
            variant="outline" 
            className="flex items-center gap-2"
            onClick={() => handleDownloadReceipt()} 
            disabled={isPrinting}
          >
            <FileText className="h-4 w-4" />
            <span>Download Invoice</span>
          </Button>
          <Button 
            variant="outline"
            className="flex items-center gap-2"
            onClick={() => handlePrintOrder(false)}
            disabled={isPrinting}
          >
            <Printer className="h-4 w-4" />
            <span>Print A4</span>
          </Button>
          <Button 
            variant="secondary" 
            className="flex items-center gap-2 bg-gradient-to-r from-emerald-500 to-teal-600 text-white hover:from-emerald-600 hover:to-teal-700"
            onClick={() => handlePrintOrder(true)} 
            disabled={isPrinting}
          >
            <Receipt className="h-4 w-4" />
            <span>Print Thermal</span>
          </Button>
        </div>
      </div>
      
      <div className="grid gap-6 md:grid-cols-2">
        <Card className="overflow-hidden border-border/50">
          <CardHeader className="bg-muted/30">
            <CardTitle>Customer Information</CardTitle>
          </CardHeader>
          <CardContent className="p-6">
            <dl className="grid gap-3">
              <div className="flex flex-col">
                <dt className="text-sm font-medium text-muted-foreground">Name</dt>
                <dd className="text-base">{order.name}</dd>
              </div>
              <div className="flex flex-col">
                <dt className="text-sm font-medium text-muted-foreground">Mobile</dt>
                <dd className="text-base">{order.mobile}</dd>
              </div>
              <div className="flex flex-col">
                <dt className="text-sm font-medium text-muted-foreground">Address</dt>
                <dd className="flex items-center gap-2">
                  <span className="text-base flex-1">{order.address}</span>
                  <a
                    href={`https://www.google.com/maps/search/?api=1&query=${order.latitude},${order.longitude}`}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="text-blue-500 hover:text-blue-700 transition-colors"
                  >
                    <MapPin className="w-5 h-5" />
                  </a>
                </dd>
              </div>
            </dl>
          </CardContent>
        </Card>

        <Card className="overflow-hidden border-border/50">
          <CardHeader className="bg-muted/30">
            <CardTitle>Order Summary</CardTitle>
          </CardHeader>
          <CardContent className="p-6">
            <dl className="grid gap-3">
              <div className="flex flex-col">
                <dt className="text-sm font-medium text-muted-foreground">Status</dt>
                <dd>
                  <Badge 
                    variant={order.orderStatus === 'DELIVERED' ? 'success' : 
                            order.orderStatus === 'CANCELLED' ? 'destructive' : 
                            'secondary'}
                    className="mt-1"
                  >
                    {order.orderStatus}
                  </Badge>
                </dd>
              </div>
              <div className="flex flex-col">
                <dt className="text-sm font-medium text-muted-foreground">Payment Method</dt>
                <dd className="text-base">{order.cod ? 'Cash on Delivery' : 'Online Payment'}</dd>
              </div>
              <div className="flex flex-col">
                <dt className="text-sm font-medium text-muted-foreground">Order Date</dt>
                <dd className="text-base">{new Date(order.createdAt).toLocaleDateString('en-IN', { 
                  day: 'numeric',
                  month: 'short', 
                  year: 'numeric',
                  hour: '2-digit',
                  minute: '2-digit'
                })}</dd>
              </div>
            </dl>
          </CardContent>
        </Card>

        <Card className="md:col-span-2 overflow-hidden border-border/50">
          <CardHeader className="bg-muted/30">
            <CardTitle>Order Items</CardTitle>
          </CardHeader>
          <CardContent className="p-0">
            <div className="divide-y">
              {order.products.map((product) => (
                <div key={product.id} className="py-4 px-6 flex items-center gap-4 hover:bg-muted/10 transition-colors">
                  <img
                    src={product.image}
                    alt={product.name}
                    className="w-16 h-16 object-cover rounded-md border border-border/50"
                    onError={(e) => {
                      e.currentTarget.src = "/placeholder.svg";
                    }}
                  />
                  <div className="flex-1 min-w-0">
                    <h3 className="font-medium truncate">{product.name}</h3>
                    <p className="text-sm text-muted-foreground">
                      {product.quantity} × {product.unit}
                    </p>
                  </div>
                  <div className="text-right">
                    <p className="font-medium">₹{product.discountPrice || product.price}</p>
                    {product.price !== product.discountPrice && (
                      <p className="text-sm text-muted-foreground line-through">
                        ₹{product.price}
                      </p>
                    )}
                  </div>
                </div>
              ))}
            </div>
            <div className="mt-4 pt-4 border-t px-6 pb-6">
              <dl className="space-y-2">
                <div className="flex justify-between text-sm">
                  <dt>Subtotal</dt>
                  <dd>₹{order.subTotal.toFixed(2)}</dd>
                </div>
                <div className="flex justify-between text-sm">
                  <dt>Discount</dt>
                  <dd>₹{order.discount.toFixed(2)}</dd>
                </div>
                {shouldShowCouponDiscount() && (
                  <div className="flex justify-between text-sm text-green-600 font-medium">
                    <dt>Coupon Discount</dt>
                    <dd>-₹{order.coupon.discountAmount || 0}</dd>
                  </div>
                )}
                <div className="flex justify-between font-medium pt-2 border-t text-base">
                  <dt>Total</dt>
                  <dd>₹{order.totalAmount.toFixed(2)}</dd>
                </div>
              </dl>
            </div>
            
            {renderCouponDetails()}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
