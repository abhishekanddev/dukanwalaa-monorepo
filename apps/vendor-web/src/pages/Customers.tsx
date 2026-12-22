
import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { getCustomersByPincode } from '@/lib/api';
import { Customer } from '@/types/api';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { Button } from '@/components/ui/button';
import { Sheet, SheetContent, SheetHeader, SheetTitle } from '@/components/ui/sheet';
import { Badge } from '@/components/ui/badge';
import { MapPin, Mail, Phone, Bell, Clock } from 'lucide-react';
import { NotificationForm } from '@/components/NotificationForm';
import { toast } from '@/hooks/use-toast';
import { format, formatDistanceToNow } from 'date-fns';

export default function Customers() {
  const [selectedCustomers, setSelectedCustomers] = useState<Customer[]>([]);
  const [isNotificationOpen, setIsNotificationOpen] = useState(false);
  const [singleCustomerNotification, setSingleCustomerNotification] = useState<Customer | null>(null);
  
  const { data, isLoading } = useQuery({
    queryKey: ['customers'],
    queryFn: getCustomersByPincode,
  });

  const toggleCustomerSelection = (customer: Customer) => {
    setSelectedCustomers(prev => {
      const isSelected = prev.some(c => c.id === customer.id);
      if (isSelected) {
        return prev.filter(c => c.id !== customer.id);
      } else {
        return [...prev, customer];
      }
    });
  };

  const selectAllCustomers = () => {
    if (data?.data && data.data.length > 0) {
      if (selectedCustomers.length === data.data.length) {
        setSelectedCustomers([]);
      } else {
        setSelectedCustomers([...data.data]);
      }
    }
  };

  const openNotificationForm = () => {
    if (selectedCustomers.length === 0) {
      toast({
        title: "No customers selected",
        description: "Please select at least one customer",
        variant: "destructive",
      });
      return;
    }
    setSingleCustomerNotification(null);
    setIsNotificationOpen(true);
  };
  
  const openSingleCustomerNotification = (customer: Customer) => {
    setSingleCustomerNotification(customer);
    setIsNotificationOpen(true);
  };

  const getAddressDisplay = (customer: Customer) => {
    if (customer.addressList && customer.addressList.length > 0) {
      const address = customer.addressList[0];
      return (
        <div className="flex items-start">
          <MapPin className="h-4 w-4 mr-1 text-gray-500 mt-0.5" />
          <div>
            <div className="text-sm">{address.line1}</div>
            <div className="text-sm text-gray-500">{address.city}, {address.state} {address.postalCode}</div>
          </div>
        </div>
      );
    }
    return <span className="text-gray-500">No address available</span>;
  };
  
  const formatLastActivity = (timestamp: number) => {
    if (!timestamp) return 'N/A';
    
    try {
      const date = new Date(timestamp);
      if (isNaN(date.getTime())) return 'Invalid date';
      
      // Show relative time if within the last 7 days
      const daysDiff = Math.floor((Date.now() - timestamp) / (1000 * 60 * 60 * 24));
      if (daysDiff < 7) {
        return formatDistanceToNow(date, { addSuffix: true });
      } else {
        // Show actual date otherwise
        return format(date, 'MMM dd, yyyy');
      }
    } catch (error) {
      console.error('Error formatting date:', error);
      return 'Date error';
    }
  };

  const totalCustomers = data?.data?.length || 0;

  return (
    <div className="container mx-auto p-4">
      <div className="flex justify-between items-center mb-6">
        <div>
          <h1 className="text-2xl font-bold">Customers</h1>
          <p className="text-gray-500">Total: {totalCustomers} customers</p>
        </div>
        <div className="space-x-2">
          {selectedCustomers.length > 0 && (
            <Button 
              onClick={openNotificationForm} 
              variant="default"
              className="flex items-center gap-2"
            >
              <Bell className="h-4 w-4" />
              Send Notification ({selectedCustomers.length})
            </Button>
          )}
        </div>
      </div>

      {isLoading ? (
        <div className="flex justify-center p-8">
          <p>Loading customers...</p>
        </div>
      ) : (
        <div className="bg-white rounded-lg shadow overflow-hidden">
          <div className="overflow-x-auto">
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead className="w-[50px]">
                    <div className="flex items-center">
                      <input 
                        type="checkbox" 
                        checked={data?.data && data.data.length > 0 && selectedCustomers.length === data.data.length}
                        onChange={selectAllCustomers}
                        className="rounded border-gray-300 text-primary focus:ring-primary"
                      />
                    </div>
                  </TableHead>
                  <TableHead>Customer</TableHead>
                  <TableHead>Contact</TableHead>
                  <TableHead>Address</TableHead>
                  <TableHead>Last Activity</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead className="w-[100px]">Actions</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {data?.data?.length ? (
                  data.data.map((customer) => (
                    <TableRow key={customer.id} className="hover:bg-gray-50">
                      <TableCell>
                        <input 
                          type="checkbox" 
                          checked={selectedCustomers.some(c => c.id === customer.id)}
                          onChange={() => toggleCustomerSelection(customer)}
                          className="rounded border-gray-300 text-primary focus:ring-primary"
                        />
                      </TableCell>
                      <TableCell>
                        <div className="font-medium">{customer.displayName}</div>
                        <div className="text-sm text-gray-500">Orders: {customer.orderCount}</div>
                      </TableCell>
                      <TableCell>
                        <div className="flex flex-col space-y-1">
                          <div className="flex items-center">
                            <Phone className="h-4 w-4 mr-1 text-gray-500" />
                            <span>{customer.mobile}</span>
                          </div>
                          {customer.email && (
                            <div className="flex items-center">
                              <Mail className="h-4 w-4 mr-1 text-gray-500" />
                              <span>{customer.email}</span>
                            </div>
                          )}
                        </div>
                      </TableCell>
                      <TableCell>
                        {getAddressDisplay(customer)}
                      </TableCell>
                      <TableCell>
                        <div className="flex items-center space-x-1">
                          <Clock className="h-4 w-4 text-gray-500" />
                          <span className="text-sm">{formatLastActivity(customer.updatedAt)}</span>
                        </div>
                      </TableCell>
                      <TableCell>
                        <Badge variant={customer.status === 'ACTIVE' ? 'success' : 'secondary'}>
                          {customer.status}
                        </Badge>
                      </TableCell>
                      <TableCell>
                        <Button
                          variant="ghost"
                          size="icon"
                          onClick={() => openSingleCustomerNotification(customer)}
                          title="Send notification"
                        >
                          <Bell className="h-4 w-4" />
                        </Button>
                      </TableCell>
                    </TableRow>
                  ))
                ) : (
                  <TableRow>
                    <TableCell colSpan={7} className="text-center py-8 text-gray-500">
                      No customers found
                    </TableCell>
                  </TableRow>
                )}
              </TableBody>
            </Table>
          </div>
        </div>
      )}

      <Sheet open={isNotificationOpen} onOpenChange={setIsNotificationOpen}>
        <SheetContent className="sm:max-w-md p-0 pt-12">
          <SheetHeader className="px-6 pt-2">
            <SheetTitle>
              {singleCustomerNotification 
                ? `Send Notification to ${singleCustomerNotification.displayName}`
                : `Send Notification (${selectedCustomers.length} recipients)`}
            </SheetTitle>
          </SheetHeader>
          <div className="h-full overflow-hidden">
            <NotificationForm 
              customers={singleCustomerNotification ? [singleCustomerNotification] : selectedCustomers} 
              onSuccess={() => {
                setIsNotificationOpen(false);
                setSingleCustomerNotification(null);
                // Optionally clear selection after sending
                // setSelectedCustomers([]);
              }}
            />
          </div>
        </SheetContent>
      </Sheet>
    </div>
  );
}
