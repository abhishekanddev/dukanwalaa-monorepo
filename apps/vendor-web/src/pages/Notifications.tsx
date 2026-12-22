
import React, { useState, useEffect } from 'react';
import { useQuery, useMutation } from '@tanstack/react-query';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Checkbox } from '@/components/ui/checkbox';
import { Avatar } from '@/components/ui/avatar';
import { ScrollArea } from '@/components/ui/scroll-area';
import { toast } from 'sonner';
import { Upload, Send, Search, Package, FolderOpen, History, User } from 'lucide-react';
import { NotificationTypeFields } from '@/components/NotificationTypeFields';
import { NotificationPreview } from '@/components/NotificationPreview';
import { FileUpload } from '@/components/FileUpload';
import { useNavigate } from 'react-router-dom';
import { getCustomersByPincode, getProducts, getCategories, sendNotifications } from '@/lib/api';
import { Customer } from '@/types/api';

interface NotificationData {
  type: 'search' | 'product' | 'category';
  title: string;
  body: string;
  imageUrl: string;
  customerIds: string[];
  vendorId: string;
  searchQuery?: string;
  productId?: string;
  categoryId?: string;
}

export default function Notifications() {
  const navigate = useNavigate();
  const [selectedCustomers, setSelectedCustomers] = useState<string[]>([]);
  const [selectAll, setSelectAll] = useState(false);
  
  const [notificationData, setNotificationData] = useState<NotificationData>({
    type: 'search',
    title: '',
    body: '',
    imageUrl: '',
    customerIds: [],
    vendorId: localStorage.getItem('vendorId') || '',
    searchQuery: ''
  });

  // Fetch customers
  const { data: customersData, isLoading: customersLoading } = useQuery({
    queryKey: ['customers'],
    queryFn: getCustomersByPincode,
  });

  // Fetch products for product type
  const { data: productsData } = useQuery({
    queryKey: ['products'],
    queryFn: () => getProducts({ limit: 100 }),
    enabled: notificationData.type === 'product'
  });

  // Fetch categories for category type
  const { data: categoriesData } = useQuery({
    queryKey: ['categories'],
    queryFn: getCategories,
    enabled: notificationData.type === 'category'
  });

  // Mutation for sending notifications
  const sendNotificationMutation = useMutation({
    mutationFn: sendNotifications,
    onSuccess: (data) => {
      toast.success(`Notification sent to ${data.data.sentTokens} customers`);
      // Reset form
      setNotificationData({
        type: 'search',
        title: '',
        body: '',
        imageUrl: '',
        customerIds: [],
        vendorId: localStorage.getItem('vendorId') || '',
        searchQuery: ''
      });
      setSelectedCustomers([]);
      setSelectAll(false);
    },
    onError: (error) => {
      console.error('Error sending notification:', error);
      toast.error('Failed to send notification');
    }
  });

  const customers: Customer[] = customersData?.data || [];
  const products = productsData?.data?.products || [];
  const categories = categoriesData?.data || [];

  const updateField = (field: keyof NotificationData, value: string) => {
    setNotificationData(prev => ({ ...prev, [field]: value }));
  };

  const handleImageUpload = (url: string) => {
    updateField('imageUrl', url);
    toast.success('Image uploaded successfully');
  };

  const generateDeeplink = () => {
    const { type, vendorId, searchQuery, productId, categoryId } = notificationData;
    
    switch (type) {
      case 'search':
        return searchQuery ? `dukanwalaa://app/search?query=${encodeURIComponent(searchQuery)}&vendorId=${vendorId}` : '';
      case 'product':
        return productId ? `dukanwalaa://app/product/${productId}?vendorId=${vendorId}` : '';
      case 'category':
        return categoryId ? `dukanwalaa://app/category/${categoryId}?vendorId=${vendorId}` : '';
      default:
        return '';
    }
  };

  const generatePayload = () => {
    const basePayload = {
      title: notificationData.title,
      body: notificationData.body,
      customerIds: selectedCustomers,
      ...(notificationData.imageUrl && { imageUrl: notificationData.imageUrl }),
      ...(generateDeeplink() && { 
        data: {
          deepLink: generateDeeplink(),
          click_action: "FLUTTER_NOTIFICATION_CLICK"
        }
      }),
    };

    return basePayload;
  };

  const handleCustomerToggle = (customerId: string, checked: boolean) => {
    if (checked) {
      setSelectedCustomers(prev => [...prev, customerId]);
    } else {
      setSelectedCustomers(prev => prev.filter(id => id !== customerId));
      setSelectAll(false);
    }
  };

  const handleSelectAll = (checked: boolean) => {
    setSelectAll(checked);
    if (checked) {
      setSelectedCustomers(customers.map(c => c.id));
    } else {
      setSelectedCustomers([]);
    }
  };

  const handleProductSelect = (productId: string) => {
    const selectedProduct = products.find(p => p.id === productId);
    updateField('productId', productId);
    if (selectedProduct && selectedProduct.mainImageUrl) {
      updateField('imageUrl', selectedProduct.mainImageUrl);
    }
  };

  const handleCategorySelect = (categoryId: string) => {
    const selectedCategory = categories.find(c => c.id === categoryId);
    updateField('categoryId', categoryId);
    if (selectedCategory && selectedCategory.imageUrl) {
      updateField('imageUrl', selectedCategory.imageUrl);
    }
  };

  const handleSendNotification = async () => {
    if (!notificationData.title || !notificationData.body || selectedCustomers.length === 0) {
      toast.error('Please fill in title, body, and select at least one customer');
      return;
    }

    const payload = generatePayload();
    sendNotificationMutation.mutate(payload);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-pink-50 to-indigo-50">
      {/* Top Navbar */}
      <div className="bg-white/80 backdrop-blur-sm border-b border-purple-200 sticky top-0 z-50">
        <div className="max-w-7xl mx-auto px-6 py-4 flex justify-between items-center">
          <div className="flex items-center space-x-3">
            <div className="w-10 h-10 bg-gradient-to-r from-purple-500 to-pink-500 rounded-lg flex items-center justify-center">
              <Send className="h-5 w-5 text-white" />
            </div>
            <h1 className="text-2xl font-bold bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent">
              Send Notifications
            </h1>
          </div>
          <Button 
            variant="outline" 
            onClick={() => navigate('/notification-history')}
            className="hover:bg-purple-50 border-purple-200"
          >
            <History className="h-4 w-4 mr-2" />
            History
          </Button>
        </div>
      </div>

      <div className="max-w-7xl mx-auto p-6">
        <div className="grid lg:grid-cols-3 gap-6">
          {/* Main Form */}
          <div className="lg:col-span-2 space-y-6">
            {/* Notification Type Selector */}
            <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
              <CardHeader className="pb-4">
                <CardTitle className="flex items-center space-x-2 text-purple-700">
                  <Send className="h-5 w-5" />
                  <span>Notification Type</span>
                </CardTitle>
              </CardHeader>
              <CardContent>
                <Tabs 
                  value={notificationData.type} 
                  onValueChange={(value) => updateField('type', value as any)}
                  className="w-full"
                >
                  <TabsList className="grid w-full grid-cols-3 bg-purple-50">
                    <TabsTrigger value="search" className="flex items-center space-x-2">
                      <Search className="h-4 w-4" />
                      <span>Search</span>
                    </TabsTrigger>
                    <TabsTrigger value="product" className="flex items-center space-x-2">
                      <Package className="h-4 w-4" />
                      <span>Product</span>
                    </TabsTrigger>
                    <TabsTrigger value="category" className="flex items-center space-x-2">
                      <FolderOpen className="h-4 w-4" />
                      <span>Category</span>
                    </TabsTrigger>
                  </TabsList>
                </Tabs>
              </CardContent>
            </Card>

            {/* Common Fields */}
            <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
              <CardHeader className="pb-4">
                <CardTitle className="text-purple-700">Common Fields</CardTitle>
              </CardHeader>
              <CardContent className="space-y-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Notification Title *
                  </label>
                  <Input
                    value={notificationData.title}
                    onChange={(e) => updateField('title', e.target.value)}
                    placeholder="Enter notification title"
                    className="border-purple-200 focus:border-purple-400"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Notification Body *
                  </label>
                  <Textarea
                    value={notificationData.body}
                    onChange={(e) => updateField('body', e.target.value)}
                    placeholder="Enter notification message"
                    className="border-purple-200 focus:border-purple-400 h-24"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Upload Image (Optional)
                  </label>
                  <div className="space-y-3">
                    <FileUpload onUploadComplete={handleImageUpload} />
                    {notificationData.imageUrl && (
                      <div className="space-y-2">
                        <img 
                          src={notificationData.imageUrl} 
                          alt="Preview" 
                          className="w-32 h-32 object-cover rounded-lg border-2 border-purple-200"
                        />
                        <Input
                          value={notificationData.imageUrl}
                          onChange={(e) => updateField('imageUrl', e.target.value)}
                          placeholder="Image URL"
                          className="border-purple-200 focus:border-purple-400"
                        />
                      </div>
                    )}
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Vendor ID (Read-only)
                  </label>
                  <Input
                    value={notificationData.vendorId}
                    readOnly
                    className="border-purple-200 bg-gray-50"
                  />
                </div>
              </CardContent>
            </Card>

            {/* Type Specific Fields */}
            <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
              <CardHeader className="pb-4">
                <CardTitle className="flex items-center space-x-2 text-purple-700">
                  {notificationData.type === 'search' && <Search className="h-5 w-5" />}
                  {notificationData.type === 'product' && <Package className="h-5 w-5" />}
                  {notificationData.type === 'category' && <FolderOpen className="h-5 w-5" />}
                  <span>{notificationData.type.charAt(0).toUpperCase() + notificationData.type.slice(1)} Configuration (Optional)</span>
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-4">
                {notificationData.type === 'search' && (
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      Search Query Text
                    </label>
                    <Input
                      value={notificationData.searchQuery || ''}
                      onChange={(e) => updateField('searchQuery', e.target.value)}
                      placeholder="Enter search query"
                      className="border-purple-200 focus:border-purple-400"
                    />
                  </div>
                )}

                {notificationData.type === 'product' && (
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      Select Product
                    </label>
                    <Select onValueChange={handleProductSelect}>
                      <SelectTrigger className="border-purple-200 focus:border-purple-400">
                        <SelectValue placeholder="Select a product" />
                      </SelectTrigger>
                      <SelectContent>
                        {products.map((product) => (
                          <SelectItem key={product.id} value={product.id}>
                            {product.name}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>
                )}

                {notificationData.type === 'category' && (
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      Select Category
                    </label>
                    <Select onValueChange={handleCategorySelect}>
                      <SelectTrigger className="border-purple-200 focus:border-purple-400">
                        <SelectValue placeholder="Select a category" />
                      </SelectTrigger>
                      <SelectContent>
                        {categories.map((category) => (
                          <SelectItem key={category.id} value={category.id}>
                            {category.name}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>
                )}

                {generateDeeplink() && (
                  <div className="bg-gray-50 p-3 rounded-lg">
                    <label className="text-xs font-medium text-gray-600 mb-1 block">Generated Deeplink:</label>
                    <code className="text-xs text-purple-600 break-all">
                      {generateDeeplink()}
                    </code>
                  </div>
                )}
              </CardContent>
            </Card>

            {/* Customer Selection */}
            <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
              <CardHeader className="pb-4">
                <CardTitle className="flex items-center space-x-2 text-purple-700">
                  <User className="h-5 w-5" />
                  <span>Select Customers *</span>
                </CardTitle>
              </CardHeader>
              <CardContent>
                {customersLoading ? (
                  <div className="text-center py-4">Loading customers...</div>
                ) : (
                  <div className="space-y-4">
                    <div className="flex items-center space-x-2">
                      <Checkbox
                        id="select-all"
                        checked={selectAll}
                        onCheckedChange={handleSelectAll}
                      />
                      <label htmlFor="select-all" className="text-sm font-medium">
                        Select All ({customers.length} customers)
                      </label>
                    </div>

                    <ScrollArea className="h-60">
                      <div className="space-y-2 pr-4">
                        {customers.map((customer) => (
                          <div key={customer.id} className="flex items-center space-x-2 py-2 border-b">
                            <Checkbox
                              id={`customer-${customer.id}`}
                              checked={selectedCustomers.includes(customer.id)}
                              onCheckedChange={(checked) => handleCustomerToggle(customer.id, checked === true)}
                            />
                            
                            <div className="flex items-center space-x-2">
                              <Avatar>
                                <div className="bg-gray-100 w-full h-full flex items-center justify-center text-gray-500">
                                  {customer.firstName.charAt(0).toUpperCase()}
                                </div>
                              </Avatar>
                              <div>
                                <div className="text-sm font-medium">{customer.displayName}</div>
                                <div className="text-xs text-gray-500">{customer.mobile}</div>
                              </div>
                            </div>
                          </div>
                        ))}
                      </div>
                    </ScrollArea>
                  </div>
                )}
              </CardContent>
            </Card>

            {/* Send Button */}
            <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
              <CardContent className="pt-6">
                <Button
                  onClick={handleSendNotification}
                  disabled={sendNotificationMutation.isPending || selectedCustomers.length === 0}
                  className="w-full bg-gradient-to-r from-purple-500 to-pink-500 hover:from-purple-600 hover:to-pink-600 text-white h-12 text-lg font-semibold rounded-xl"
                >
                  {sendNotificationMutation.isPending ? (
                    <div className="flex items-center space-x-2">
                      <div className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin" />
                      <span>Sending...</span>
                    </div>
                  ) : (
                    <div className="flex items-center space-x-2">
                      <Send className="h-5 w-5" />
                      <span>Send Notification ({selectedCustomers.length} customers)</span>
                    </div>
                  )}
                </Button>
              </CardContent>
            </Card>
          </div>

          {/* Preview Panel */}
          <div className="lg:col-span-1">
            <NotificationPreview 
              data={generatePayload()}
              deeplink={generateDeeplink()}
            />
          </div>
        </div>
      </div>
    </div>
  );
}
