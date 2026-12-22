
import React, { useRef, useCallback, useState } from 'react';
import { useQuery, useInfiniteQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Search, PlusCircle, CheckCircle2, XCircle, Loader2, Filter, LayoutGrid, ListFilter, SlidersHorizontal } from 'lucide-react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { Card, CardContent, CardHeader, CardTitle, CardFooter } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Switch } from '@/components/ui/switch';
import { getProducts, updateProductStatus } from '@/lib/api';
import { useDebounce } from '@/hooks/useDebounce';
import { toast } from 'sonner';
import {
  Pagination,
  PaginationContent,
  PaginationEllipsis,
  PaginationItem,
  PaginationLink,
  PaginationNext,
  PaginationPrevious,
} from "@/components/ui/pagination";

export default function Products() {
  const [searchParams, setSearchParams] = useSearchParams();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  
  const search = searchParams.get('search') || '';
  const pageParam = parseInt(searchParams.get('page') || '1');
  const debouncedSearch = useDebounce(search, 300);
  const limit = 12;
  
  const updateStatusMutation = useMutation({
    mutationFn: ({ productId, isActive }: { productId: string, isActive: boolean }) => 
      updateProductStatus(productId, isActive),
    onSuccess: () => {
      toast.success('Product status updated successfully');
      queryClient.invalidateQueries({ queryKey: ['products'] });
    },
    onError: (error) => {
      console.error('Failed to update product status:', error);
      toast.error('Failed to update product status');
    }
  });

  // Replace infinite query with regular query for better pagination
  const {
    data: productsData,
    isLoading,
    isError,
  } = useQuery({
    queryKey: ['products', debouncedSearch, pageParam],
    queryFn: () => getProducts({ 
      search: debouncedSearch, 
      page: pageParam, 
      limit 
    }),
  });

  // Get metadata from response
  const metadata = productsData?.data?.metadata;
  const totalItems = metadata?.totalItems || 0;
  const totalPages = metadata?.totalPages || 1;
  const currentPage = metadata?.currentPage || 1;
  const hasNextPage = metadata?.hasNextPage || false;
  const hasPrevPage = metadata?.hasPrevPage || false;
  const products = productsData?.data?.products || [];

  const handleSearch = (value: string) => {
    setSearchParams({ search: value, page: '1' });
  };
  
  const toggleProductStatus = (productId: string, currentStatus: boolean) => {
    updateStatusMutation.mutate({ 
      productId, 
      isActive: !currentStatus 
    });
  };

  const handlePageChange = (page: number) => {
    setSearchParams(prev => {
      const newParams = new URLSearchParams(prev);
      newParams.set('page', page.toString());
      return newParams;
    });
  };

  // Generate array of visible page numbers
  const getVisiblePages = () => {
    const delta = 1; // How many pages to show on each side of current page
    const range = [];
    const rangeWithDots = [];
    let l;
    
    for (let i = Math.max(1, currentPage - delta); i <= Math.min(totalPages, currentPage + delta); i++) {
      range.push(i);
    }

    if (range[0] > 1) {
      range.unshift(1);
    }
    
    if (range[range.length - 1] < totalPages) {
      range.push(totalPages);
    }

    for (let i of range) {
      if (l) {
        if (i - l === 2) {
          rangeWithDots.push(l + 1);
        } else if (i - l !== 1) {
          rangeWithDots.push('...');
        }
      }
      rangeWithDots.push(i);
      l = i;
    }
    
    return rangeWithDots;
  };

  return (
    <div className="space-y-6 pb-16 relative">
      {/* Fixed header with search and controls */}
      <div className="sticky top-0 z-10 bg-background pt-1 pb-4 border-b border-border/40">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-bold tracking-tight bg-gradient-to-r from-emerald-600 to-teal-500 bg-clip-text text-transparent">Products</h1>
            {!isLoading && (
              <p className="text-muted-foreground text-sm mt-1">
                Total Products: {totalItems}
              </p>
            )}
          </div>
          <Button 
            onClick={() => navigate('/products/new')} 
            className="bg-gradient-to-r from-emerald-500 to-teal-600 hover:from-emerald-600 hover:to-teal-700 transition-all shadow-md hover:shadow-lg"
          >
            <PlusCircle className="mr-2 h-4 w-4" /> Add Product
          </Button>
        </div>

        <div className="flex gap-2 mt-4">
          <div className="relative flex-grow">
            <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
            <Input
              placeholder="Search products by name..."
              value={search}
              onChange={(e) => handleSearch(e.target.value)}
              className="pl-10 transition-all focus-visible:ring-2 focus-visible:ring-emerald-500/30 focus-within:shadow-md"
            />
          </div>
          <Button variant="outline" size="icon" className="flex-shrink-0">
            <SlidersHorizontal className="h-4 w-4" />
          </Button>
        </div>
      </div>

      {isLoading ? (
        <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
          {Array.from({ length: 8 }).map((_, i) => (
            <Card key={i} className="overflow-hidden animate-pulse">
              <div className="aspect-square bg-muted"></div>
              <CardHeader>
                <div className="h-6 bg-muted rounded"></div>
              </CardHeader>
              <CardContent>
                <div className="space-y-3">
                  <div className="h-4 bg-muted rounded"></div>
                  <div className="h-4 bg-muted rounded w-2/3"></div>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      ) : isError ? (
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="rounded-full bg-red-100 p-6 mb-4">
            <XCircle className="h-10 w-10 text-red-500" />
          </div>
          <h2 className="text-xl font-semibold">Error loading products</h2>
          <p className="text-muted-foreground mt-2 mb-6">
            There was an error loading your products. Please try again.
          </p>
          <Button onClick={() => queryClient.invalidateQueries({ queryKey: ['products'] })}>
            Retry
          </Button>
        </div>
      ) : products.length > 0 ? (
        <>
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {products.map((product) => (
              <Card 
                key={product.id} 
                className={`overflow-hidden group transition-all duration-300 hover:shadow-lg border border-border/50 ${product.isActive ? 'hover:border-primary/20' : 'opacity-70 hover:border-red-300/20 bg-gray-50/50'}`}
              >
                <div className="aspect-square overflow-hidden bg-muted/20 relative">
                  <img
                    src={product.mainImageUrl || product.images[0]}
                    alt={product.name}
                    className={`h-full w-full object-cover transition-transform duration-300 ${product.isActive ? 'group-hover:scale-105' : 'grayscale'}`}
                    onError={(e) => {
                      e.currentTarget.src = "/placeholder.svg";
                    }}
                  />
                  <div className="absolute top-2 right-2">
                    <Badge 
                      variant={product.isActive ? "success" : "destructive"} 
                      className="bg-white/80 backdrop-blur-sm text-xs font-medium"
                    >
                      {product.isActive ? (
                        <><CheckCircle2 className="h-3 w-3 mr-1" /> Active</>
                      ) : (
                        <><XCircle className="h-3 w-3 mr-1" /> Inactive</>
                      )}
                    </Badge>
                  </div>
                  {product.discountPrice && (
                    <div className="absolute top-2 left-2">
                      <Badge className="bg-emerald-600 hover:bg-emerald-700">
                        {calculateDiscountPercentage(product.price, product.discountPrice)}% OFF
                      </Badge>
                    </div>
                  )}
                </div>
                <CardHeader className="pb-2">
                  <div className="flex items-start justify-between">
                    <CardTitle className="line-clamp-2 text-lg">{product.name}</CardTitle>
                    <div className="flex items-center space-x-1 pt-1">
                      <Switch
                        checked={!!product.isActive}
                        onCheckedChange={() => toggleProductStatus(product.id!, !!product.isActive)}
                        aria-label={`Toggle ${product.name} active status`}
                      />
                    </div>
                  </div>
                  <div className="flex items-center gap-2 mt-1">
                    <Badge variant="outline" className="w-fit">{product.unit}</Badge>
                    {product.productType && (
                      <Badge variant="secondary" className="w-fit text-xs">{product.productType}</Badge>
                    )}
                  </div>
                </CardHeader>
                <CardContent>
                  <div className="space-y-3">
                    <div className="flex items-baseline gap-2">
                      {product.discountPrice ? (
                        <>
                          <p className="text-xl font-semibold">₹{product.discountPrice}</p>
                          <p className="text-sm text-muted-foreground line-through">₹{product.price}</p>
                        </>
                      ) : (
                        <p className="text-xl font-semibold">₹{product.price}</p>
                      )}
                    </div>
                    <div className="flex justify-between items-center">
                      <div>
                        <p className="text-xs text-muted-foreground">In Stock</p>
                        <p className={`text-sm font-medium ${parseInt(product.stock.toString()) < 10 ? 'text-red-500' : ''}`}>
                          {product.stock} {parseInt(product.stock.toString()) === 1 ? 'unit' : 'units'}
                        </p>
                      </div>
                      <Button
                        variant="outline"
                        size="sm"
                        onClick={() => navigate(`/products/${product.id}`)}
                        className="transition-all hover:bg-primary hover:text-primary-foreground"
                      >
                        Edit
                      </Button>
                    </div>
                  </div>
                </CardContent>
                <CardFooter className="pt-0 pb-4">
                  <p className="text-xs text-muted-foreground line-clamp-1">
                    {product.description?.substring(0, 100)}
                  </p>
                </CardFooter>
              </Card>
            ))}
          </div>

          {/* Pagination */}
          {totalPages > 1 && (
            <Pagination className="mt-8">
              <PaginationContent>
                <PaginationItem>
                  <PaginationPrevious 
                    onClick={() => hasPrevPage && handlePageChange(currentPage - 1)}
                    className={!hasPrevPage ? 'opacity-50 pointer-events-none' : 'cursor-pointer'}
                  />
                </PaginationItem>
                
                {getVisiblePages().map((page, i) => (
                  <PaginationItem key={i}>
                    {page === '...' ? (
                      <PaginationEllipsis />
                    ) : (
                      <PaginationLink
                        isActive={currentPage === page}
                        onClick={() => handlePageChange(page as number)}
                        className="cursor-pointer"
                      >
                        {page}
                      </PaginationLink>
                    )}
                  </PaginationItem>
                ))}
                
                <PaginationItem>
                  <PaginationNext 
                    onClick={() => hasNextPage && handlePageChange(currentPage + 1)}
                    className={!hasNextPage ? 'opacity-50 pointer-events-none' : 'cursor-pointer'}
                  />
                </PaginationItem>
              </PaginationContent>
            </Pagination>
          )}
        </>
      ) : (
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="rounded-full bg-muted p-6 mb-4">
            <Search className="h-10 w-10 text-muted-foreground" />
          </div>
          <h2 className="text-xl font-semibold">No products found</h2>
          <p className="text-muted-foreground mt-2 mb-6">
            {search ? `No products match "${search}"` : "You haven't added any products yet"}
          </p>
          <Button onClick={() => navigate('/products/new')}>Add Your First Product</Button>
        </div>
      )}
    </div>
  );
}

// Helper function to calculate and display discount percentage
function calculateDiscountPercentage(originalPrice: string, discountPrice: string): number {
  const original = parseFloat(originalPrice);
  const discounted = parseFloat(discountPrice);
  
  if (isNaN(original) || isNaN(discounted) || original <= 0 || discounted >= original) {
    return 0;
  }
  
  return Math.round(((original - discounted) / original) * 100);
}

