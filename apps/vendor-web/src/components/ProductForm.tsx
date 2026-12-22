
import React, { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import type { Product } from '@/types/api';
import { ImageUploader } from '@/components/ImageUploader';
import { CategorySelector } from '@/components/CategorySelector';
import { toast } from 'sonner';
import { checkUniqueProduct } from '@/lib/api';
import { useDebounce } from '@/hooks/useDebounce';
import { AlertCircle } from 'lucide-react';
import { Alert, AlertDescription } from '@/components/ui/alert';

type FormData = Omit<Product, 'id' | 'vendorId' | 'sku' | 'mainImageUrl' | 'isActive' | 'createdAt' | 'updatedAt'>;

interface ProductFormProps {
  defaultValues?: Partial<FormData>;
  onSubmit: (data: FormData) => void;
  isSubmitting: boolean;
  isEdit: boolean;
  images: string[];
  setImages: React.Dispatch<React.SetStateAction<string[]>>;
  selectedCategories: string[];
  setSelectedCategories: React.Dispatch<React.SetStateAction<string[]>>;
  onCancel: () => void;
}

export function ProductForm({
  defaultValues,
  onSubmit,
  isSubmitting,
  isEdit,
  images,
  setImages,
  selectedCategories,
  setSelectedCategories,
  onCancel,
}: ProductFormProps) {
  const { register, handleSubmit, formState: { errors }, reset, setValue, watch } = useForm<FormData>({
    defaultValues: defaultValues || {},
  });
  
  const [duplicateProductWarning, setDuplicateProductWarning] = useState<string | null>(null);
  const [similarProducts, setSimilarProducts] = useState<Product[]>([]);
  const [showSimilarProducts, setShowSimilarProducts] = useState(false);
  
  const productName = watch('name');
  const debouncedProductName = useDebounce(productName, 500);
  
  // This useEffect will update the form values when defaultValues changes
  useEffect(() => {
    if (defaultValues) {
      console.log('Resetting form with values:', defaultValues);
      reset(defaultValues);
    }
  }, [defaultValues, reset]);
  
  // Check for duplicate products when name changes
  useEffect(() => {
    const checkDuplicateProduct = async () => {
      if (debouncedProductName && debouncedProductName.length >= 3 && !isEdit) {
        try {
          const response = await checkUniqueProduct(debouncedProductName);
          
          if (response.data && response.data.length > 0) {
            setSimilarProducts(response.data);
            setShowSimilarProducts(true);
            setDuplicateProductWarning("Similar products already exist. Select from below or continue with a new product.");
          } else {
            setSimilarProducts([]);
            setShowSimilarProducts(false);
            setDuplicateProductWarning(null);
          }
        } catch (error) {
          console.error('Error checking for duplicate product:', error);
          setDuplicateProductWarning(null);
        }
      } else {
        setSimilarProducts([]);
        setShowSimilarProducts(false);
        setDuplicateProductWarning(null);
      }
    };
    
    checkDuplicateProduct();
  }, [debouncedProductName, isEdit]);
  
  const handleSelectSimilarProduct = (product: Product) => {
    // Fill in the form with the selected product data
    setValue('name', product.name);
    setValue('description', product.description);
    setValue('price', product.price.toString());
    if (product.discountPrice) setValue('discountPrice', product.discountPrice.toString());
    setValue('stock', parseInt(product.stock.toString(), 10));
    setValue('unit', product.unit);
    
    // Set images and categories
    if (product.images && product.images.length > 0) {
      setImages(product.images);
    }
    
    if (product.categoryIds && product.categoryIds.length > 0) {
      setSelectedCategories(product.categoryIds);
    }
    
    // Hide the similar products list and warning
    setShowSimilarProducts(false);
    setDuplicateProductWarning(null);
    
    toast.info("Product details auto-filled. You can edit them before saving.");
  };

  const handleFormSubmit = (data: FormData) => {
    if (images.length === 0) {
      toast.error('Please upload at least one image');
      return;
    }
    if (selectedCategories.length === 0) {
      toast.error('Please select at least one category');
      return;
    }
    onSubmit(data);
  };

  const handleImageUpload = (url: string) => {
    setImages(prev => [...prev, url]);
  };

  const handleRemoveImage = (indexToRemove: number) => {
    setImages(prev => prev.filter((_, index) => index !== indexToRemove));
  };

  return (
    <form onSubmit={handleSubmit(handleFormSubmit)} className="space-y-4">
      <div>
        <Input 
          {...register('name', { required: 'Product name is required' })} 
          placeholder="Product Name"
        />
        {errors.name && <span className="text-red-500">{errors.name.message}</span>}
        
        {duplicateProductWarning && (
          <Alert variant="destructive" className="mt-2">
            <AlertCircle className="h-4 w-4" />
            <AlertDescription>{duplicateProductWarning}</AlertDescription>
          </Alert>
        )}
        
        {showSimilarProducts && similarProducts.length > 0 && (
          <div className="mt-2 border rounded-md p-2 bg-muted/50">
            <h4 className="text-sm font-medium mb-2">Similar Products</h4>
            <div className="space-y-2 max-h-40 overflow-y-auto">
              {similarProducts.map((product) => (
                <div 
                  key={product.id} 
                  className="p-2 bg-background rounded flex justify-between items-center cursor-pointer hover:bg-muted"
                  onClick={() => handleSelectSimilarProduct(product)}
                >
                  <div>
                    <p className="font-medium">{product.name}</p>
                    <p className="text-xs text-muted-foreground">₹{product.price} • {product.unit}</p>
                  </div>
                  <Button type="button" variant="secondary" size="sm" onClick={() => handleSelectSimilarProduct(product)}>
                    Use This
                  </Button>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
      
      <div>
        <Input 
          {...register('price', { required: 'Price is required' })} 
          placeholder="Price" 
          type="number"
        />
        {errors.price && <span className="text-red-500">{errors.price.message}</span>}
      </div>

      <div>
        <Input 
          {...register('discountPrice')} 
          placeholder="Discount Price" 
          type="number"
        />
      </div>

      <div>
        <Input 
          {...register('stock', { 
            required: 'Stock is required',
            min: { value: 0, message: 'Stock cannot be negative' }
          })} 
          placeholder="Stock" 
          type="number"
        />
        {errors.stock && <span className="text-red-500">{errors.stock.message}</span>}
      </div>

      <div>
        <Input 
          {...register('unit', { required: 'Unit is required' })} 
          placeholder="Unit (e.g., kg, pcs)"
        />
        {errors.unit && <span className="text-red-500">{errors.unit.message}</span>}
      </div>

      <div>
        <Textarea 
          {...register('description', { required: 'Description is required' })} 
          placeholder="Description"
        />
        {errors.description && <span className="text-red-500">{errors.description.message}</span>}
      </div>

      <CategorySelector 
        selectedCategories={selectedCategories}
        setSelectedCategories={setSelectedCategories}
      />

      <ImageUploader 
        images={images}
        onUploadComplete={handleImageUpload}
        onRemoveImage={handleRemoveImage}
      />

      <div className="flex gap-2">
        <Button type="submit" disabled={isSubmitting}>
          {isSubmitting ? 'Saving...' : `Save ${isEdit ? 'Changes' : 'Product'}`}
        </Button>
        <Button type="button" variant="outline" onClick={onCancel}>
          Cancel
        </Button>
      </div>
    </form>
  );
}
