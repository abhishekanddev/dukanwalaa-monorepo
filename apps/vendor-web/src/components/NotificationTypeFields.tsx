
import React from 'react';
import { Input } from '@/components/ui/input';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Search, Package, FolderOpen } from 'lucide-react';

interface NotificationData {
  type: 'search' | 'product' | 'category';
  searchQuery?: string;
  productId?: string;
  categoryId?: string;
  vendorId: string;
}

interface Props {
  type: 'search' | 'product' | 'category';
  data: NotificationData;
  updateField: (field: keyof NotificationData, value: string) => void;
}

export function NotificationTypeFields({ type, data, updateField }: Props) {
  const renderSearchFields = () => (
    <div className="space-y-4">
      <div>
        <label className="flex items-center space-x-2 text-sm font-medium text-gray-700 mb-2">
          <Search className="h-4 w-4" />
          <span>Search Query Text</span>
        </label>
        <Input
          value={data.searchQuery || ''}
          onChange={(e) => updateField('searchQuery', e.target.value)}
          placeholder="Enter search query"
          className="border-purple-200 focus:border-purple-400"
        />
      </div>
      
      <div className="bg-gray-50 p-3 rounded-lg">
        <label className="text-xs font-medium text-gray-600 mb-1 block">Generated Deeplink:</label>
        <code className="text-xs text-purple-600 break-all">
          dukanwalaa://app/search?query={data.searchQuery || '{searchText}'}&vendorId={data.vendorId || '{vendorId}'}
        </code>
      </div>
    </div>
  );

  const renderProductFields = () => (
    <div className="space-y-4">
      <div>
        <label className="flex items-center space-x-2 text-sm font-medium text-gray-700 mb-2">
          <Package className="h-4 w-4" />
          <span>Product Selection</span>
        </label>
        <Select onValueChange={(value) => updateField('productId', value)}>
          <SelectTrigger className="border-purple-200 focus:border-purple-400">
            <SelectValue placeholder="Select a product" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="product1">Sample Product 1</SelectItem>
            <SelectItem value="product2">Sample Product 2</SelectItem>
            <SelectItem value="product3">Sample Product 3</SelectItem>
          </SelectContent>
        </Select>
      </div>

      <div>
        <label className="text-sm font-medium text-gray-700 mb-2 block">
          Product ID (Manual Entry)
        </label>
        <Input
          value={data.productId || ''}
          onChange={(e) => updateField('productId', e.target.value)}
          placeholder="Enter product ID"
          className="border-purple-200 focus:border-purple-400"
        />
      </div>
      
      <div className="bg-gray-50 p-3 rounded-lg">
        <label className="text-xs font-medium text-gray-600 mb-1 block">Generated Deeplink:</label>
        <code className="text-xs text-purple-600 break-all">
          dukanwalaa://app/product/{data.productId || '{productId}'}?vendorId={data.vendorId || '{vendorId}'}
        </code>
      </div>
    </div>
  );

  const renderCategoryFields = () => (
    <div className="space-y-4">
      <div>
        <label className="flex items-center space-x-2 text-sm font-medium text-gray-700 mb-2">
          <FolderOpen className="h-4 w-4" />
          <span>Category Selection</span>
        </label>
        <Select onValueChange={(value) => updateField('categoryId', value)}>
          <SelectTrigger className="border-purple-200 focus:border-purple-400">
            <SelectValue placeholder="Select a category" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="category1">Sample Category 1</SelectItem>
            <SelectItem value="category2">Sample Category 2</SelectItem>
            <SelectItem value="category3">Sample Category 3</SelectItem>
          </SelectContent>
        </Select>
      </div>

      <div>
        <label className="text-sm font-medium text-gray-700 mb-2 block">
          Category ID (Manual Entry)
        </label>
        <Input
          value={data.categoryId || ''}
          onChange={(e) => updateField('categoryId', e.target.value)}
          placeholder="Enter category ID"
          className="border-purple-200 focus:border-purple-400"
        />
      </div>
      
      <div className="bg-gray-50 p-3 rounded-lg">
        <label className="text-xs font-medium text-gray-600 mb-1 block">Generated Deeplink:</label>
        <code className="text-xs text-purple-600 break-all">
          dukanwalaa://app/category/{data.categoryId || '{categoryId}'}?vendorId={data.vendorId || '{vendorId}'}
        </code>
      </div>
    </div>
  );

  const getIcon = () => {
    switch (type) {
      case 'search': return <Search className="h-5 w-5" />;
      case 'product': return <Package className="h-5 w-5" />;
      case 'category': return <FolderOpen className="h-5 w-5" />;
    }
  };

  const getTitle = () => {
    switch (type) {
      case 'search': return 'Search Configuration';
      case 'product': return 'Product Configuration';
      case 'category': return 'Category Configuration';
    }
  };

  return (
    <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
      <CardHeader className="pb-4">
        <CardTitle className="flex items-center space-x-2 text-purple-700">
          {getIcon()}
          <span>{getTitle()}</span>
        </CardTitle>
      </CardHeader>
      <CardContent>
        {type === 'search' && renderSearchFields()}
        {type === 'product' && renderProductFields()}
        {type === 'category' && renderCategoryFields()}
      </CardContent>
    </Card>
  );
}
