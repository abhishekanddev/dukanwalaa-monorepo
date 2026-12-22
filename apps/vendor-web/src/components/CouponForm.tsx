
import React, { useState, useEffect } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { zodResolver } from '@hookform/resolvers/zod';
import { useMutation, useQuery } from '@tanstack/react-query';
import { createCoupon, updateCoupon, getProducts } from '@/lib/api';
import { Coupon } from '@/types/api';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { toast } from 'sonner';
import {
  Form,
  FormControl,
  FormDescription,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
} from '@/components/ui/form';
import { RadioGroup, RadioGroupItem } from '@/components/ui/radio-group';
import { 
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import { Switch } from '@/components/ui/switch';
import { Textarea } from '@/components/ui/textarea';
import { Calendar } from "@/components/ui/calendar";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { CalendarIcon } from "lucide-react";
import { format } from "date-fns";
import { cn } from "@/lib/utils";

const formSchema = z.object({
  code: z.string().min(3, 'Code must be at least 3 characters'),
  description: z.string().optional(),
  discountType: z.enum(['percentage', 'fixed', 'free_product']),
  discountValue: z.coerce.number().min(0, 'Discount value must be positive'),
  maxDiscount: z.coerce.number().min(0).optional().nullable(),
  minCartValue: z.coerce.number().min(0).optional().nullable(),
  userEligibility: z.enum(['all', 'new', 'specific']).default('all'),
  validFrom: z.date(),
  validTill: z.date().refine(date => date > new Date(), {
    message: 'End date must be in the future',
  }),
  usageLimit: z.coerce.number().int().min(0).optional().nullable(),
  userUsageLimit: z.coerce.number().int().min(0).optional().nullable(),
  rewardProductId: z.string().optional().nullable(),
  rewardProductName: z.string().optional().nullable(),
  rewardProductImage: z.string().optional().nullable(),
  rewardTriggerValue: z.coerce.number().min(0).optional().nullable(),
  isActive: z.boolean().default(true),
});

type FormValues = z.infer<typeof formSchema>;

interface CouponFormProps {
  coupon?: Coupon;
  onSuccess: () => void;
}

export function CouponForm({ coupon, onSuccess }: CouponFormProps) {
  const isEdit = !!coupon;
  const [selectedProduct, setSelectedProduct] = useState<{id: string, name: string, image: string} | null>(null);

  // Fetch products for free product type
  const { data: productsData } = useQuery({
    queryKey: ['products-dropdown'],
    queryFn: () => getProducts({ limit: 100 }),
    enabled: true,
  });

  // Convert timestamp to Date object for form initialization
  const getDateFromTimestamp = (timestamp: number | string | undefined): Date => {
    if (!timestamp) return new Date();
    
    // Handle numeric timestamp (milliseconds)
    if (typeof timestamp === 'number') {
      return new Date(timestamp);
    }
    
    // Try parsing string timestamp
    try {
      return new Date(timestamp);
    } catch (e) {
      console.error("Invalid date format:", e);
      return new Date();
    }
  };

  const defaultValues: Partial<FormValues> = {
    code: '',
    description: '',
    discountType: 'percentage',
    discountValue: 0,
    maxDiscount: null,
    minCartValue: null,
    userEligibility: 'all',
    validFrom: new Date(),
    validTill: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000), // 30 days from now
    usageLimit: null,
    userUsageLimit: null,
    rewardProductId: null,
    rewardProductName: null,
    rewardProductImage: null,
    rewardTriggerValue: null,
    isActive: true,
  };

  const form = useForm<FormValues>({
    resolver: zodResolver(formSchema),
    defaultValues: coupon ? {
      ...defaultValues,
      code: coupon.code,
      description: coupon.description || '',
      discountType: coupon.discountType as any,
      discountValue: coupon.discountValue,
      maxDiscount: coupon.maxDiscount || null,
      minCartValue: coupon.minCartValue || null,
      userEligibility: coupon.userEligibility as any,
      validFrom: getDateFromTimestamp(coupon.validFrom),
      validTill: getDateFromTimestamp(coupon.validTill),
      usageLimit: coupon.usageLimit || null,
      userUsageLimit: coupon.userUsageLimit || null,
      rewardProductId: coupon.rewardProductId || null,
      rewardProductName: coupon.rewardProductName || null,
      rewardProductImage: coupon.rewardProductImage || null,
      rewardTriggerValue: coupon.rewardTriggerValue || null,
      isActive: coupon.isActive,
    } : defaultValues,
  });

  const discountType = form.watch('discountType');

  // Set up selected product from existing coupon data
  useEffect(() => {
    if (isEdit && coupon?.rewardProductId && coupon.rewardProductName) {
      setSelectedProduct({
        id: coupon.rewardProductId,
        name: coupon.rewardProductName,
        image: coupon.rewardProductImage || ''
      });
      
      // Ensure these values are set in the form
      form.setValue('rewardProductId', coupon.rewardProductId);
      form.setValue('rewardProductName', coupon.rewardProductName);
      form.setValue('rewardProductImage', coupon.rewardProductImage || '');
    }
  }, [coupon, isEdit, form]);

  // Handle product selection and update form values
  const handleProductSelection = (productId: string) => {
    const selectedProduct = productsData?.data?.products?.find(product => product.id === productId);
    
    if (selectedProduct) {
      console.log('Selected product for reward:', selectedProduct);
      
      const productImage = selectedProduct.mainImageUrl || selectedProduct.images?.[0] || '';
      
      // Make sure to set these values in the form
      form.setValue('rewardProductId', productId);
      form.setValue('rewardProductName', selectedProduct.name);
      form.setValue('rewardProductImage', productImage);
      
      console.log('Setting reward product fields:', {
        id: productId,
        name: selectedProduct.name,
        image: productImage
      });
      
      setSelectedProduct({
        id: productId,
        name: selectedProduct.name,
        image: productImage
      });
    }
  };

  const mutation = useMutation({
    mutationFn: (data: FormValues) => {
      // Log the form data before submission
      console.log('Submitting coupon form data:', data);
      
      // Get explicit values for required fields to ensure they're included
      const rewardProductName = data.rewardProductName || selectedProduct?.name;
      const rewardProductImage = data.rewardProductImage || selectedProduct?.image;
      
      // Convert the form data to the API format
      const couponData: Partial<Coupon> = {
        ...data,
        // Convert Date objects to timestamps (milliseconds)
        validFrom: data.validFrom.getTime(),
        validTill: data.validTill.getTime(),
        // Explicitly include product fields - critically important!
        rewardProductId: data.rewardProductId || undefined,
        rewardProductName: rewardProductName || undefined,
        rewardProductImage: rewardProductImage || undefined,
        rewardTriggerValue: data.rewardTriggerValue || undefined,
        // Convert null values to undefined
        maxDiscount: data.maxDiscount || undefined,
        minCartValue: data.minCartValue || undefined,
        usageLimit: data.usageLimit || undefined,
        userUsageLimit: data.userUsageLimit || undefined,
      };
      
      console.log('Processed coupon data for API:', couponData);
      
      if (isEdit && coupon?.id) {
        return updateCoupon(coupon.id, couponData);
      }
      return createCoupon(couponData);
    },
    onSuccess: (data) => {
      console.log('Coupon save success response:', data);
      toast.success(`Coupon ${isEdit ? 'updated' : 'created'} successfully`);
      onSuccess();
    },
    onError: (error) => {
      console.error('Coupon form error:', error);
      toast.error(`Failed to ${isEdit ? 'update' : 'create'} coupon`);
    },
  });

  const onSubmit = (data: FormValues) => {
    console.log('Form submitted with values:', data);
    // Add verification for required fields based on discount type
    if (data.discountType === 'free_product' && !data.rewardProductId) {
      toast.error('Please select a reward product');
      return;
    }
    
    // Double check that product name and image are set for free product
    if (data.discountType === 'free_product') {
      if (!data.rewardProductName || !data.rewardProductImage) {
        console.log('Product name or image missing, using selected product data');
        if (selectedProduct) {
          form.setValue('rewardProductName', selectedProduct.name);
          form.setValue('rewardProductImage', selectedProduct.image);
        } else {
          toast.error('Product information is incomplete');
          return;
        }
      }
    }
    
    mutation.mutate(data);
  };

  return (
    <div className="p-2">
      <Form {...form}>
        <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            {/* Left column */}
            <div className="space-y-6">
              <FormField
                control={form.control}
                name="code"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>Coupon Code*</FormLabel>
                    <FormControl>
                      <Input placeholder="Enter coupon code (e.g. WELCOME20)" {...field} />
                    </FormControl>
                    <FormDescription>
                      This is the code users will enter to apply the coupon
                    </FormDescription>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="description"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>Description</FormLabel>
                    <FormControl>
                      <Textarea 
                        placeholder="Enter coupon description" 
                        className="resize-none h-24" 
                        {...field} 
                        value={field.value || ''}
                      />
                    </FormControl>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="discountType"
                render={({ field }) => (
                  <FormItem className="space-y-3">
                    <FormLabel>Discount Type*</FormLabel>
                    <FormControl>
                      <RadioGroup
                        onValueChange={field.onChange}
                        defaultValue={field.value}
                        className="flex flex-col space-y-1"
                      >
                        <FormItem className="flex items-center space-x-3 space-y-0">
                          <FormControl>
                            <RadioGroupItem value="percentage" />
                          </FormControl>
                          <FormLabel className="font-normal">
                            Percentage (%)
                          </FormLabel>
                        </FormItem>
                        <FormItem className="flex items-center space-x-3 space-y-0">
                          <FormControl>
                            <RadioGroupItem value="fixed" />
                          </FormControl>
                          <FormLabel className="font-normal">
                            Fixed Amount (₹)
                          </FormLabel>
                        </FormItem>
                        <FormItem className="flex items-center space-x-3 space-y-0">
                          <FormControl>
                            <RadioGroupItem value="free_product" />
                          </FormControl>
                          <FormLabel className="font-normal">
                            Free Product
                          </FormLabel>
                        </FormItem>
                      </RadioGroup>
                    </FormControl>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="discountValue"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>
                      {discountType === 'percentage' ? 'Discount Percentage*' : 
                       discountType === 'fixed' ? 'Discount Amount (₹)*' : 
                       'Discount Value*'}
                    </FormLabel>
                    <FormControl>
                      <Input 
                        type="number" 
                        min={0} 
                        step={discountType === 'percentage' ? 1 : 0.01}
                        {...field} 
                        onChange={e => field.onChange(parseFloat(e.target.value) || 0)}
                      />
                    </FormControl>
                    <FormMessage />
                  </FormItem>
                )}
              />

              {discountType === 'percentage' && (
                <FormField
                  control={form.control}
                  name="maxDiscount"
                  render={({ field }) => (
                    <FormItem>
                      <FormLabel>Maximum Discount Amount (₹)</FormLabel>
                      <FormControl>
                        <Input
                          type="number"
                          min={0}
                          step={0.01}
                          placeholder="Optional"
                          value={field.value === null ? '' : field.value}
                          onChange={e => field.onChange(e.target.value === '' ? null : parseFloat(e.target.value))}
                        />
                      </FormControl>
                      <FormDescription>
                        The maximum discount amount allowed, even if the percentage would result in a higher value
                      </FormDescription>
                      <FormMessage />
                    </FormItem>
                  )}
                />
              )}

              <FormField
                control={form.control}
                name="minCartValue"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>Minimum Cart Value (₹)</FormLabel>
                    <FormControl>
                      <Input 
                        type="number" 
                        min={0} 
                        step={0.01}
                        placeholder="Optional"
                        value={field.value === null ? '' : field.value}
                        onChange={e => field.onChange(e.target.value === '' ? null : parseFloat(e.target.value))}
                      />
                    </FormControl>
                    <FormDescription>
                      The minimum order value required to apply this coupon
                    </FormDescription>
                    <FormMessage />
                  </FormItem>
                )}
              />

              {discountType === 'free_product' && (
                <>
                  <FormField
                    control={form.control}
                    name="rewardProductId"
                    render={({ field }) => (
                      <FormItem>
                        <FormLabel>Free Product*</FormLabel>
                        <Select 
                          onValueChange={(value) => handleProductSelection(value)} 
                          defaultValue={field.value || undefined}
                        >
                          <FormControl>
                            <SelectTrigger>
                              <SelectValue placeholder="Select a product" />
                            </SelectTrigger>
                          </FormControl>
                          <SelectContent>
                            {productsData?.data?.products?.map((product) => (
                              <SelectItem key={product.id} value={product.id!}>
                                {product.name}
                              </SelectItem>
                            )) || (
                              <SelectItem value="loading" disabled>
                                Loading products...
                              </SelectItem>
                            )}
                          </SelectContent>
                        </Select>
                        <FormDescription>
                          Select the product that will be given for free
                        </FormDescription>
                        <FormMessage />
                      </FormItem>
                    )}
                  />
                  
                  {/* Display selected product info */}
                  {selectedProduct && (
                    <div className="p-3 border rounded-md bg-gray-50">
                      <p className="font-medium text-sm">Selected product:</p>
                      <div className="flex items-center mt-2">
                        {selectedProduct.image && (
                          <img 
                            src={selectedProduct.image} 
                            alt={selectedProduct.name}
                            className="w-12 h-12 rounded-md object-cover mr-3"
                          />
                        )}
                        <span>{selectedProduct.name}</span>
                      </div>
                    </div>
                  )}
                  
                  <FormField
                    control={form.control}
                    name="rewardTriggerValue"
                    render={({ field }) => (
                      <FormItem>
                        <FormLabel>Minimum Quantity Required*</FormLabel>
                        <FormControl>
                          <Input 
                            type="number" 
                            min={1} 
                            step={1}
                            value={field.value === null ? '' : field.value}
                            onChange={e => field.onChange(e.target.value === '' ? null : parseInt(e.target.value, 10))}
                          />
                        </FormControl>
                        <FormDescription>
                          How many items must be purchased to get the free product
                        </FormDescription>
                        <FormMessage />
                      </FormItem>
                    )}
                  />
                </>
              )}
            </div>

            {/* Right column */}
            <div className="space-y-6">
              <FormField
                control={form.control}
                name="validFrom"
                render={({ field }) => (
                  <FormItem className="flex flex-col">
                    <FormLabel>Valid From*</FormLabel>
                    <Popover>
                      <PopoverTrigger asChild>
                        <FormControl>
                          <Button
                            variant={"outline"}
                            className={cn(
                              "w-full pl-3 text-left font-normal",
                              !field.value && "text-muted-foreground"
                            )}
                          >
                            {field.value ? (
                              format(field.value, "PPP")
                            ) : (
                              <span>Pick a date</span>
                            )}
                            <CalendarIcon className="ml-auto h-4 w-4 opacity-50" />
                          </Button>
                        </FormControl>
                      </PopoverTrigger>
                      <PopoverContent className="w-auto p-0" align="start">
                        <Calendar
                          mode="single"
                          selected={field.value}
                          onSelect={field.onChange}
                          disabled={(date) => date < new Date(new Date().setHours(0, 0, 0, 0))}
                          initialFocus
                          className={cn("p-3 pointer-events-auto")}
                        />
                      </PopoverContent>
                    </Popover>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="validTill"
                render={({ field }) => (
                  <FormItem className="flex flex-col">
                    <FormLabel>Valid Till*</FormLabel>
                    <Popover>
                      <PopoverTrigger asChild>
                        <FormControl>
                          <Button
                            variant={"outline"}
                            className={cn(
                              "w-full pl-3 text-left font-normal",
                              !field.value && "text-muted-foreground"
                            )}
                          >
                            {field.value ? (
                              format(field.value, "PPP")
                            ) : (
                              <span>Pick a date</span>
                            )}
                            <CalendarIcon className="ml-auto h-4 w-4 opacity-50" />
                          </Button>
                        </FormControl>
                      </PopoverTrigger>
                      <PopoverContent className="w-auto p-0" align="start">
                        <Calendar
                          mode="single"
                          selected={field.value}
                          onSelect={field.onChange}
                          disabled={(date) => date <= new Date(form.getValues("validFrom"))}
                          initialFocus
                          className={cn("p-3 pointer-events-auto")}
                        />
                      </PopoverContent>
                    </Popover>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="userEligibility"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>User Eligibility</FormLabel>
                    <Select onValueChange={field.onChange} defaultValue={field.value}>
                      <FormControl>
                        <SelectTrigger>
                          <SelectValue placeholder="Select who can use this coupon" />
                        </SelectTrigger>
                      </FormControl>
                      <SelectContent>
                        <SelectItem value="all">All users</SelectItem>
                        <SelectItem value="new">New users only</SelectItem>
                        <SelectItem value="specific">Specific users</SelectItem>
                      </SelectContent>
                    </Select>
                    <FormDescription>
                      Define who can use this coupon
                    </FormDescription>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="usageLimit"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>Total Usage Limit</FormLabel>
                    <FormControl>
                      <Input 
                        type="number" 
                        min={0} 
                        step={1}
                        placeholder="Unlimited"
                        value={field.value === null ? '' : field.value}
                        onChange={e => field.onChange(e.target.value === '' ? null : parseInt(e.target.value, 10))}
                      />
                    </FormControl>
                    <FormDescription>
                      Maximum number of times this coupon can be used in total (leave empty for unlimited)
                    </FormDescription>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="userUsageLimit"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>Per User Usage Limit</FormLabel>
                    <FormControl>
                      <Input 
                        type="number" 
                        min={0} 
                        step={1}
                        placeholder="Unlimited"
                        value={field.value === null ? '' : field.value}
                        onChange={e => field.onChange(e.target.value === '' ? null : parseInt(e.target.value, 10))}
                      />
                    </FormControl>
                    <FormDescription>
                      Maximum number of times a single user can use this coupon (leave empty for unlimited)
                    </FormDescription>
                    <FormMessage />
                  </FormItem>
                )}
              />

              <FormField
                control={form.control}
                name="isActive"
                render={({ field }) => (
                  <FormItem className="flex flex-row items-center justify-between rounded-lg border p-3 shadow-sm">
                    <div className="space-y-0.5">
                      <FormLabel>Active Status</FormLabel>
                      <FormDescription>
                        Enable or disable this coupon
                      </FormDescription>
                    </div>
                    <FormControl>
                      <Switch
                        checked={field.value}
                        onCheckedChange={field.onChange}
                      />
                    </FormControl>
                  </FormItem>
                )}
              />
            </div>
          </div>

          <div className="flex justify-end gap-4 pt-4">
            <Button type="button" variant="outline" onClick={onSuccess}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? 'Saving...' : isEdit ? 'Update Coupon' : 'Create Coupon'}
            </Button>
          </div>
        </form>
      </Form>
    </div>
  );
}
