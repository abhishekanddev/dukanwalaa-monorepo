# Frontend Integration Guide

## Overview
This guide helps frontend developers integrate with the Customer API efficiently.

## Getting Started

### 1. TypeScript Integration
Copy `types.ts` to your project for type safety:
```bash
cp docs/types.ts src/types/api.ts
```

### 2. Required Dependencies
Add these to your `package.json`:
```json
{
  "dependencies": {
    "axios": "^1.x.x",
    "react-query": "^3.x.x"  // Optional but recommended
  }
}
```

### 3. API Client Setup
```typescript
// src/api/client.ts
import axios from 'axios';

const apiClient = axios.create({
    baseURL: process.env.REACT_APP_API_URL || 'http://localhost:4040/api/v1',
    headers: {
        'Content-Type': 'application/json'
    }
});

// Add auth interceptor
apiClient.interceptors.request.use(config => {
    const token = localStorage.getItem('token');
    if (token) {
        config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
});

// Handle 401 responses
apiClient.interceptors.response.use(
    response => response,
    error => {
        if (error.response?.status === 401) {
            // Handle token expiration
            localStorage.removeItem('token');
            window.location.href = '/login';
        }
        return Promise.reject(error);
    }
);

export default apiClient;
```

### 4. API Hooks Setup
```typescript
// src/hooks/useProducts.ts
import { useQuery, useMutation, useQueryClient } from 'react-query';
import { Product, PaginationQuery, APIResponse, PaginatedResponse } from '../types/api';
import apiClient from '../api/client';

export function useProducts(query: PaginationQuery) {
    return useQuery<APIResponse<PaginatedResponse<Product>>>(
        ['products', query],
        async () => {
            const params = new URLSearchParams({
                page: String(query.page || 1),
                limit: String(query.limit || 10),
                sortBy: query.sortBy || 'createdAt',
                order: query.order || 'desc',
                ...(query.search && { search: query.search }),
                ...(query.category && { category: query.category }),
                ...(query.minPrice && { minPrice: String(query.minPrice) }),
                ...(query.maxPrice && { maxPrice: String(query.maxPrice) }),
                ...(query.isActive !== undefined && { isActive: String(query.isActive) })
            });

            const { data } = await apiClient.get(`/product/list?${params}`);
            return data;
        }
    );
}

export function useCreateProduct() {
    const queryClient = useQueryClient();

    return useMutation<
        APIResponse<Product>,
        Error,
        Omit<Product, 'id' | 'sku' | 'createdAt' | 'updatedAt'>
    >(
        async (product) => {
            const { data } = await apiClient.post('/product', product);
            return data;
        },
        {
            onSuccess: () => {
                queryClient.invalidateQueries('products');
            }
        }
    );
}
```

## Common Integration Patterns

### 1. Error Handling
```typescript
function ProductList() {
    const { data, error, isLoading } = useProducts({
        page: 1,
        limit: 10
    });

    if (isLoading) return <LoadingSpinner />;
    
    if (error) {
        return (
            <ErrorMessage
                message={error instanceof Error ? error.message : 'An error occurred'}
                retry={() => queryClient.invalidateQueries('products')}
            />
        );
    }

    return (
        <div>
            {data?.data?.products.map(product => (
                <ProductCard key={product.id} product={product} />
            ))}
        </div>
    );
}
```

### 2. Pagination
```typescript
function Pagination({ metadata, onPageChange }) {
    return (
        <div className="pagination">
            <button
                disabled={!metadata.hasPrevPage}
                onClick={() => onPageChange(metadata.currentPage - 1)}
            >
                Previous
            </button>
            <span>
                Page {metadata.currentPage} of {metadata.totalPages}
            </span>
            <button
                disabled={!metadata.hasNextPage}
                onClick={() => onPageChange(metadata.currentPage + 1)}
            >
                Next
            </button>
        </div>
    );
}
```

### 3. Search and Filters
```typescript
function SearchFilters({ onSearch, onFilter }) {
    const [searchTerm, setSearchTerm] = useState('');
    const debouncedSearch = useDebounce(searchTerm, 300);

    useEffect(() => {
        onSearch(debouncedSearch);
    }, [debouncedSearch]);

    return (
        <div className="filters">
            <input
                type="text"
                value={searchTerm}
                onChange={e => setSearchTerm(e.target.value)}
                placeholder="Search products..."
            />
            <PriceRangeFilter onFilter={onFilter} />
            <CategoryFilter onFilter={onFilter} />
        </div>
    );
}
```

### 4. Form Handling
```typescript
function ProductForm({ onSubmit, initialData }) {
    const { mutate, isLoading } = useCreateProduct();

    const handleSubmit = async (values) => {
        try {
            await mutate(values);
            toast.success('Product created successfully');
        } catch (error) {
            toast.error(error instanceof Error ? error.message : 'An error occurred');
        }
    };

    return (
        <Formik
            initialValues={initialData || {
                name: '',
                description: '',
                price: '',
                categoryIds: [],
                stock: 0,
                images: []
            }}
            validationSchema={productSchema}
            onSubmit={handleSubmit}
        >
            {/* Form fields */}
        </Formik>
    );
}
```

## Best Practices

1. **State Management**
   - Use React Query for server state
   - Use local state for UI-only state
   - Implement proper loading states
   - Handle errors gracefully

2. **Performance**
   - Implement debouncing for search
   - Use pagination for large lists
   - Implement infinite scroll where appropriate
   - Cache responses when possible

3. **User Experience**
   - Show loading indicators
   - Provide clear error messages
   - Implement optimistic updates
   - Add proper form validation

4. **Security**
   - Never store sensitive data in localStorage
   - Implement proper token management
   - Validate all user inputs
   - Handle token expiration gracefully

## Common Issues and Solutions

1. **Token Expiration**
   - Implement refresh token flow
   - Redirect to login when needed
   - Clear invalid tokens

2. **Rate Limiting**
   - Implement exponential backoff
   - Show appropriate messages
   - Cache responses when possible

3. **Data Validation**
   - Validate before API calls
   - Show clear error messages
   - Provide input guidance

4. **Image Handling**
   - Validate image sizes
   - Handle upload errors
   - Show upload progress
   - Implement image preview

## Need Help?
- Check the API documentation
- Use the Postman collection
- Review error handling guide
- Check example components
