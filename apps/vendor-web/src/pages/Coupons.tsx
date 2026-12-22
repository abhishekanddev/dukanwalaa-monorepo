
import React, { useState, useEffect } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { getCouponsByVendorId, deleteCoupon } from '@/lib/api';
import { Coupon } from '@/types/api';
import { Button } from '@/components/ui/button';
import { toast } from 'sonner';
import { Tag, Edit, Trash2, Plus, Calendar } from 'lucide-react';
import { Dialog, DialogContent, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { CouponForm } from '@/components/CouponForm';
import { format } from 'date-fns';
import { useAuth } from '@/contexts/AuthContext';

export default function Coupons() {
  const [page, setPage] = useState(1);
  const [isCreateOpen, setIsCreateOpen] = useState(false);
  const [isEditOpen, setIsEditOpen] = useState(false);
  const [selectedCoupon, setSelectedCoupon] = useState<Coupon | null>(null);
  
  const queryClient = useQueryClient();
  const { vendor } = useAuth();
  
  const { data, isLoading } = useQuery({
    queryKey: ['coupons', page, vendor?.id],
    queryFn: () => vendor?.id ? getCouponsByVendorId(vendor.id, page) : null,
    enabled: !!vendor?.id,
  });

  const deleteMutation = useMutation({
    mutationFn: (id: string) => deleteCoupon(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['coupons'] });
      toast.success('Coupon deleted successfully');
    },
    onError: (error) => {
      console.error('Delete coupon error:', error);
      toast.error('Failed to delete coupon');
    },
  });

  const handleEdit = (coupon: Coupon) => {
    setSelectedCoupon(coupon);
    setIsEditOpen(true);
  };

  const handleDelete = (id: string) => {
    if (window.confirm('Are you sure you want to delete this coupon?')) {
      deleteMutation.mutate(id);
    }
  };

  const formatDate = (dateStr: string | Date | number) => {
    try {
      return format(new Date(dateStr), 'MMM dd, yyyy');
    } catch (error) {
      return 'Invalid Date';
    }
  };

  const getDiscountDisplay = (coupon: Coupon) => {
    switch (coupon.discountType) {
      case 'percentage':
        return `${coupon.discountValue}%`;
      case 'fixed':
        return `₹${coupon.discountValue}`;
      case 'free_product':
        return 'Free Product';
      default:
        return 'N/A';
    }
  };

  const getBadgeClass = (type: string) => {
    switch (type) {
      case 'percentage':
        return 'bg-purple-100 text-purple-800';
      case 'fixed':
        return 'bg-blue-100 text-blue-800';
      case 'free_product':
        return 'bg-green-100 text-green-800';
      default:
        return 'bg-gray-100 text-gray-800';
    }
  };

  return (
    <div className="container mx-auto p-4">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold">Coupons</h1>
        <Button onClick={() => setIsCreateOpen(true)} className="flex items-center gap-2">
          <Plus className="w-4 h-4" />
          Create Coupon
        </Button>
      </div>

      {isLoading ? (
        <div className="flex justify-center p-8">
          <p>Loading coupons...</p>
        </div>
      ) : (
        <div className="bg-white rounded-lg shadow overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-gray-50">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Code</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Discount</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Validity</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Minimum Cart</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200">
                {data?.data?.length ? (
                  data.data.map((coupon) => (
                    <tr key={coupon.id} className="hover:bg-gray-50">
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="flex items-center">
                          <Tag className="w-4 h-4 text-purple-600 mr-2" />
                          <div className="font-medium">{coupon.code}</div>
                        </div>
                        <div className="text-sm text-gray-500 truncate max-w-xs">{coupon.description}</div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${getBadgeClass(coupon.discountType)}`}>
                          {getDiscountDisplay(coupon)}
                        </span>
                        {coupon.maxDiscount ? (
                          <div className="text-xs text-gray-500 mt-1">
                            Max: ₹{coupon.maxDiscount}
                          </div>
                        ) : null}

                        {coupon.discountType === 'free_product' && coupon.rewardProductName && (
                          <div className="flex items-center mt-2">
                            {coupon.rewardProductImage && (
                              <img 
                                src={coupon.rewardProductImage}
                                alt={coupon.rewardProductName}
                                className="w-8 h-8 rounded object-cover mr-2"
                              />
                            )}
                            <span className="text-xs">{coupon.rewardProductName}</span>
                          </div>
                        )}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="flex items-center">
                          <Calendar className="w-4 h-4 text-gray-500 mr-2" />
                          <div>
                            <div className="text-sm">{formatDate(coupon.validFrom)}</div>
                            <div className="text-sm text-gray-500">to {formatDate(coupon.validTill)}</div>
                          </div>
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        {coupon.minCartValue ? `₹${coupon.minCartValue}` : 'None'}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${coupon.isActive ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-800'}`}>
                          {coupon.isActive ? 'Active' : 'Inactive'}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                        <div className="flex space-x-2">
                          <Button variant="ghost" size="sm" onClick={() => handleEdit(coupon)}>
                            <Edit className="w-4 h-4" />
                          </Button>
                          <Button 
                            variant="ghost" 
                            size="sm" 
                            onClick={() => handleDelete(coupon.id!)}
                            className="text-red-600 hover:text-red-900"
                          >
                            <Trash2 className="w-4 h-4" />
                          </Button>
                        </div>
                      </td>
                    </tr>
                  ))
                ) : (
                  <tr>
                    <td colSpan={6} className="px-6 py-4 text-center text-sm text-gray-500">
                      No coupons found. Create your first coupon now!
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
          
          {data?.metadata && (
            <div className="flex items-center justify-between px-6 py-3 border-t border-gray-200">
              <div className="text-sm text-gray-500">
                Showing {((page - 1) * (data.metadata.itemsPerPage || 10)) + 1} to {Math.min(page * (data.metadata.itemsPerPage || 10), data.metadata.totalItems)} of {data.metadata.totalItems} results
              </div>
              <div className="flex space-x-2">
                <Button
                  variant="outline"
                  size="sm"
                  disabled={!data.metadata.hasPrevPage}
                  onClick={() => setPage(p => Math.max(1, p - 1))}
                >
                  Previous
                </Button>
                <Button
                  variant="outline"
                  size="sm"
                  disabled={!data.metadata.hasNextPage}
                  onClick={() => setPage(p => p + 1)}
                >
                  Next
                </Button>
              </div>
            </div>
          )}
        </div>
      )}
      
      {/* Create Coupon Dialog */}
      <Dialog open={isCreateOpen} onOpenChange={setIsCreateOpen}>
        <DialogContent className="max-w-3xl max-h-[90vh] overflow-y-auto">
          <DialogHeader>
            <DialogTitle>Create New Coupon</DialogTitle>
          </DialogHeader>
          <CouponForm 
            onSuccess={() => {
              setIsCreateOpen(false);
              queryClient.invalidateQueries({ queryKey: ['coupons'] });
            }}
          />
        </DialogContent>
      </Dialog>
      
      {/* Edit Coupon Dialog */}
      <Dialog open={isEditOpen} onOpenChange={setIsEditOpen}>
        <DialogContent className="max-w-3xl max-h-[90vh] overflow-y-auto">
          <DialogHeader>
            <DialogTitle>Edit Coupon</DialogTitle>
          </DialogHeader>
          {selectedCoupon && (
            <CouponForm 
              coupon={selectedCoupon}
              onSuccess={() => {
                setIsEditOpen(false);
                queryClient.invalidateQueries({ queryKey: ['coupons'] });
              }}
            />
          )}
        </DialogContent>
      </Dialog>
    </div>
  );
}
