import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { useMutation, useQuery } from '@tanstack/react-query';
import { toast } from 'sonner';
import { addProduct, updateProduct, getProductById } from '@/lib/api';
import type { Product } from '@/types/api';
import { ProductForm } from '@/components/ProductForm';

type FormData = Omit<Product, 'id' | 'vendorId' | 'sku' | 'mainImageUrl' | 'isActive' | 'createdAt' | 'updatedAt'>;

export default function AddEditProduct() {
  const { id } = useParams();
  const navigate = useNavigate();
  const isEdit = Boolean(id);
  const [images, setImages] = useState<string[]>([]);
  const [selectedCategories, setSelectedCategories] = useState<string[]>([]);
  const [formInitialValues, setFormInitialValues] = useState<Partial<FormData>>({});

  // Add loading state to show a loading indicator
  const [isLoading, setIsLoading] = useState(isEdit);

  const { data: productData, isSuccess } = useQuery({
    queryKey: ['product', id],
    queryFn: () => getProductById(id),
    enabled: isEdit,
  });

  useEffect(() => {
    if (isEdit && isSuccess && productData?.data) {
      const product = productData.data;
      console.log('Product data:', product);
      // Make sure to parse numeric values correctly
      const formData = {
        name: product.name,
        description: product.description,
        price: product.price.toString(),  // Ensure it's a string
        discountPrice: product.discountPrice ? product.discountPrice.toString() : undefined,
        stock: parseInt(product.stock, 10),  // Ensure it's a number
        unit: product.unit,
        categoryIds: product.categoryIds || product.categoryIDs || [],
        productType: product.productType || 'Grocery',
        attributes: product.attributes,
      };
      
      console.log('Setting form initial values:', formData);
      
      // Set form initial values
      setFormInitialValues(formData);
      
      // Set images and categories
      setImages(product.images || []);
      setSelectedCategories(product.categoryIds || product.categoryIDs || []);
      
      // Set loading to false
      setIsLoading(false);
    }
  }, [productData, isEdit, isSuccess]);

  const mutation = useMutation({
    mutationFn: (data: FormData) => {
      const productData = {
        ...data,
        images,
        categoryIds: selectedCategories,
        productType: 'Grocery',
        attributes: {
          returnPolicy: '',
          disclaimer: '',
        },
        price: data.price.toString(),
        discountPrice: data.discountPrice?.toString() || '',
        stock: Number(data.stock),
      };

      console.log('Product data before sending to API:', productData);

      if (isEdit && id) {
        return updateProduct(id, productData);
      }
      return addProduct(productData);
    },
    onSuccess: (data) => {
      console.log('API response:', data);
      toast.success(`Product ${isEdit ? 'updated' : 'added'} successfully`);
      navigate('/products');
    },
    onError: (error) => {
      console.error('Product save error:', error);
      toast.error('Failed to save product');
    },
  });

  const handleSubmit = (data: FormData) => {
    mutation.mutate(data);
  };

  return (
    <div className="max-w-2xl mx-auto p-6">
      <h1 className="text-2xl font-bold mb-6">{isEdit ? 'Edit' : 'Add'} Product</h1>
      
      {isLoading ? (
        <div className="flex justify-center">
          <p>Loading product data...</p>
        </div>
      ) : (
        <ProductForm
          defaultValues={formInitialValues}
          onSubmit={handleSubmit}
          isSubmitting={mutation.isPending}
          isEdit={isEdit}
          images={images}
          setImages={setImages}
          selectedCategories={selectedCategories}
          setSelectedCategories={setSelectedCategories}
          onCancel={() => navigate('/products')}
        />
      )}
    </div>
  );
}