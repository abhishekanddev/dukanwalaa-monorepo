import React, { useState, useEffect, useCallback, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Box,
  Button,
  TextField,
  Typography,
  Paper,
  InputAdornment,
  IconButton,
  Grid,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  Chip,
  alpha,
  useTheme,
  CircularProgress
} from '@mui/material';
import SearchIcon from '@mui/icons-material/Search';
import AddIcon from '@mui/icons-material/Add';
import ClearIcon from '@mui/icons-material/Clear';
import productsService from '../services/products.service';
import categoriesService from '../services/categories.service';
import ProductGrid from '../components/products/ProductGrid';

const ProductManagement = () => {
  const navigate = useNavigate();
  const theme = useTheme();
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [loadingMore, setLoadingMore] = useState(false);
  const [error, setError] = useState(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [editingProduct, setEditingProduct] = useState(null);
  const [categories, setCategories] = useState([]);
  const [hasMore, setHasMore] = useState(true);
  const observer = useRef();
  
  // Pagination and Filters State
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1); // New state for total pages
  const [filters, setFilters] = useState({
    category: '',
    minPrice: 0,
    isActive: true
  });

  const lastProductElementRef = useCallback(node => {
    if (loading) return;
    if (observer.current) observer.current.disconnect();
    observer.current = new IntersectionObserver(entries => {
      if (entries[0].isIntersecting && hasMore) {
        setPage(prevPage => prevPage + 1);
      }
    });
    if (node) observer.current.observe(node);
  }, [loading, hasMore]);

  const fetchProducts = useCallback(async (pageNum = 1, append = false) => {
    try {
      if (append) {
        setLoadingMore(true);
      } else {
        setLoading(true);
      }
      setError(null);

      const data = await productsService.getAllProducts({
        page: pageNum,
        limit: 12,
        search: searchQuery,
        category: filters.category,
        minPrice: filters.minPrice,
        isActive: filters.isActive,
      });
      
      console.log('Fetched products data:', data); // Log the fetched data

      if (!data?.status || !data?.data) {
        throw new Error('Invalid response format');
      }

      const { products: productData = [], metadata = {} } = data.data;
      const products = productData.map(product => ({
        ...product,
        mainImageUrl: product.mainImageUrl || ''
      }));

      setProducts(prevProducts => {
        if (append) {
          // Filter out any duplicates that might occur during fast scrolling
          const newProducts = products.filter(
            newProduct => !prevProducts.some(
              existingProduct => existingProduct.id === newProduct.id
            )
          );
          return [...prevProducts, ...newProducts];
        }
        return products;
      });

      // Check if we have more pages to load based on metadata
      setHasMore(metadata.hasNextPage);
      setTotalPages(metadata.totalPages);
    } catch (err) {
      setError('Failed to fetch products. Please try again later.');
      console.error('Error fetching products:', err);
    } finally {
      setLoading(false);
      setLoadingMore(false);
    }
  }, [searchQuery, filters]);

  // Initial load and search handling
  useEffect(() => {
    const delayDebounceFn = setTimeout(() => {
      setPage(1);
      setProducts([]);
      setHasMore(true);
      fetchProducts(1, false);
    }, searchQuery ? 500 : 0);
    return () => clearTimeout(delayDebounceFn);
  }, [searchQuery, filters, fetchProducts]);

  // Load more when page changes
  useEffect(() => {
    if (page > 1 && hasMore) {
      fetchProducts(page, true);
    }
  }, [page, fetchProducts, hasMore]);

  // Fetch categories
  useEffect(() => {
    const loadCategories = async () => {
      try {
        const data = await categoriesService.getCategories();
        setCategories(data);
      } catch (err) {
        console.error('Error fetching categories:', err);
      }
    };
    loadCategories();
  }, []);

  const handleSearch = useCallback(() => {
    if (searchQuery.trim()) {
      setPage(1);
      setProducts([]);
      setHasMore(true);
      fetchProducts(1, false);
    }
  }, [searchQuery, fetchProducts]);

  const handleClearSearch = useCallback(() => {
    setSearchQuery('');
  }, []);

  const handleFilterChange = useCallback((key, value) => {
    console.log('Updated filters:', {
      ...filters,
      [key]: value
    });
    setFilters(prev => {
      // If clearing a filter, reset to default value
      if (value === '') {
        if (key === 'category') return { ...prev, [key]: '' };
        if (key === 'isActive') return { ...prev, [key]: true };
      }
      return { ...prev, [key]: value };
    });
  }, []);

  const handleEdit = (product) => {
    navigate(`/products/edit/${product.id}`, { 
      state: { product } 
    });
  };

  const handleDelete = async (product) => {
    if (window.confirm(`Are you sure you want to delete "${product.name}"?`)) {
      try {
        setLoading(true);
        setError(null);
        await productsService.deleteProduct(product.id);
        await fetchProducts(1, false);
      } catch (err) {
        setError('Failed to delete product. Please try again later.');
        console.error('Error deleting product:', err);
      } finally {
        setLoading(false);
      }
    }
  };

  const handleToggleVisibility = async (product) => {
    try {
      setLoading(true);
      setError(null);
      await productsService.editProduct(product.id, {
        ...product,
        isActive: !product.isActive
      });
      await fetchProducts(1, false);
    } catch (err) {
      setError('Failed to update product visibility. Please try again later.');
      console.error('Error updating product visibility:', err);
    } finally {
      setLoading(false);
    }
  };

  const handleCategoryUpdate = async (productId, newCategories) => {
    try {
      // Update the products list with new categories
      setProducts(prevProducts => 
        prevProducts.map(product => {
          if (product.id === productId) {
            // Find category names for the new category IDs
            const categoryNames = categories
              .filter(cat => newCategories.includes(cat.id))
              .map(cat => cat.name);
            
            return {
              ...product,
              categoryIds: newCategories,
              categoryNames
            };
          }
          return product;
        })
      );
    } catch (err) {
      setError('Failed to update product categories. Please try again later.');
      console.error('Error updating product categories:', err);
    }
  };

  return (
    <Box sx={{ p: 3 }}>
      <Paper 
        elevation={2}
        sx={{ 
          p: 3,
          borderRadius: 2,
          background: `linear-gradient(to right bottom, ${alpha(theme.palette.primary.light, 0.04)}, ${alpha(theme.palette.primary.light, 0.02)})`,
        }}
      >
        {/* Header */}
        <Box 
          sx={{ 
            display: 'flex', 
            justifyContent: 'space-between', 
            alignItems: 'center', 
            mb: 4,
            pb: 2,
            borderBottom: 1,
            borderColor: 'divider'
          }}
        >
          <Box>
            <Typography 
              variant="h4" 
              component="h1"
              sx={{ 
                fontWeight: 600,
                mb: 1
              }}
            >
              Products
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Manage your product catalog, inventory, and visibility
            </Typography>
          </Box>
          <Button
            variant="contained"
            color="primary"
            startIcon={<AddIcon />}
            onClick={() => navigate('/products/add')}
            sx={{ 
              px: 3,
              py: 1,
              borderRadius: 2,
              boxShadow: 2,
              '&:hover': {
                boxShadow: 4
              }
            }}
          >
            Add Product
          </Button>
        </Box>

        {/* Filters Section */}
        <Paper 
          variant="outlined" 
          sx={{ 
            p: 2, 
            mb: 3,
            borderRadius: 2,
            borderColor: 'divider'
          }}
        >
          <Grid container spacing={3}>
            {/* Search Bar */}
            <Grid item xs={12} md={6}>
              <TextField
                fullWidth
                variant="outlined"
                placeholder="Search products..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                onKeyPress={(e) => e.key === 'Enter' && handleSearch()}
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <SearchIcon color="action" />
                    </InputAdornment>
                  ),
                  endAdornment: searchQuery && (
                    <InputAdornment position="end">
                      <IconButton 
                        onClick={handleClearSearch} 
                        size="small"
                        sx={{ 
                          '&:hover': { 
                            bgcolor: alpha(theme.palette.primary.main, 0.1)
                          }
                        }}
                      >
                        <ClearIcon />
                      </IconButton>
                    </InputAdornment>
                  ),
                  sx: {
                    borderRadius: 2,
                    '& .MuiOutlinedInput-notchedOutline': {
                      borderColor: 'divider'
                    }
                  }
                }}
              />
            </Grid>

            {/* Category Filter */}
            <Grid item xs={12} md={3}>
              <FormControl fullWidth>
                <InputLabel>Category</InputLabel>
                <Select
                  value={filters.category}
                  label="Category"
                  onChange={(e) => handleFilterChange('category', e.target.value)}
                  sx={{ 
                    borderRadius: 2,
                    '& .MuiOutlinedInput-notchedOutline': {
                      borderColor: 'divider'
                    }
                  }}
                >
                  <MenuItem value="">All Categories</MenuItem>
                  {categories.map((category) => (
                    <MenuItem key={category.id} value={category.id}>
                      {category.name}
                    </MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>

            {/* Active/Inactive Filter */}
            <Grid item xs={12} md={3}>
              <FormControl fullWidth>
                <InputLabel>Status</InputLabel>
                <Select
                  value={filters.isActive}
                  label="Status"
                  onChange={(e) => handleFilterChange('isActive', e.target.value)}
                  sx={{ 
                    borderRadius: 2,
                    '& .MuiOutlinedInput-notchedOutline': {
                      borderColor: 'divider'
                    }
                  }}
                >
                  <MenuItem value={true}>Active</MenuItem>
                  <MenuItem value={false}>Inactive</MenuItem>
                </Select>
              </FormControl>
            </Grid>
          </Grid>
        </Paper>

        {/* Active Filters */}
        <Box sx={{ mb: 3, display: 'flex', flexWrap: 'wrap', gap: 1 }}>
          {Object.entries(filters).map(([key, value]) => {
            if (!value || (key === 'isActive' && value === true)) return null;
            let label = '';
            switch (key) {
              case 'category':
                const category = categories.find(c => c.id === value);
                label = category ? `Category: ${category.name}` : '';
                break;
              case 'isActive':
                label = `Status: ${value ? 'Active' : 'Inactive'}`;
                break;
              default:
                label = `${key}: ${value}`;
            }
            if (!label) return null;
            return (
              <Chip
                key={key}
                label={label}
                onDelete={() => handleFilterChange(key, '')}
                size="small"
              />
            );
          })}
        </Box>

        {/* Product Grid */}
        <Box>
          <ProductGrid
            products={products}
            loading={loading && !products.length} // Only show full loading on initial load
            error={error}
            onEdit={handleEdit}
            onDelete={handleDelete}
            onToggleVisibility={handleToggleVisibility}
            onCategoryUpdate={handleCategoryUpdate}
            onErrorClose={() => setError(null)}
            lastProductElementRef={lastProductElementRef}
            page={page}
          />
          
          {/* Loading indicator for infinite scroll */}
          {loadingMore && hasMore && (
            <Box sx={{ display: 'flex', justifyContent: 'center', py: 3 }}>
              <CircularProgress size={32} />
            </Box>
          )}
        </Box>

      </Paper>
    </Box>
  );
};

export default ProductManagement;
