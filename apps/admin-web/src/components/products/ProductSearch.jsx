import React, { useState, useEffect } from 'react';
import PropTypes from 'prop-types';
import {
  Box,
  TextField,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  Typography,
  CircularProgress,
  Alert,
  Grid,
  Button,
  Stack
} from '@mui/material';
import FilterListIcon from '@mui/icons-material/FilterList';
import SortIcon from '@mui/icons-material/Sort';
import ClearAllIcon from '@mui/icons-material/ClearAll';
import productsService from '../../services/products.service';
import categoriesService from '../../services/categories.service';
import DashboardProductList from '../dashboard/DashboardProductList';

const ProductSearch = ({ 
  selectedProducts, 
  setSelectedProducts, 
  disabled = false,
  error = null 
}) => {
  const [productList, setProductList] = useState([]);
  const [loading, setLoading] = useState(false);
  const [searchError, setSearchError] = useState('');
  const [searchQuery, setSearchQuery] = useState('');
  const [categories, setCategories] = useState([]);
  const [selectedCategory, setSelectedCategory] = useState('');
  const [sortBy, setSortBy] = useState('name');
  const [loadingCategories, setLoadingCategories] = useState(false);

  useEffect(() => {
    const fetchCategories = async () => {
      try {
        setLoadingCategories(true);
        const categoriesData = await categoriesService.getCategories();
        setCategories(categoriesData || []);
      } catch (err) {
        console.error('Error fetching categories:', err);
      } finally {
        setLoadingCategories(false);
      }
    };

    fetchCategories();
  }, []);

  useEffect(() => {
    const fetchProducts = async () => {
      if (!searchQuery.trim() && !selectedCategory) {
        setProductList([]);
        return;
      }

      try {
        setLoading(true);
        setSearchError('');
        const response = await productsService.getAllProducts({ 
          search: searchQuery,
          category: selectedCategory,
          limit: 50
        });
        
        if (response?.data?.products) {
          let products = response.data.products;
          
          // Apply sorting
          products = [...products].sort((a, b) => {
            if (sortBy === 'price') {
              const priceA = parseFloat(a.price);
              const priceB = parseFloat(b.price);
              return priceA - priceB;
            }
            return a.name.localeCompare(b.name);
          });
          
          setProductList(products);
          if (products.length === 0) {
            setSearchError('No products found matching your search');
          }
        } else {
          setSearchError('Failed to load products. Please try again.');
        }
      } catch (err) {
        console.error('Error fetching products:', err);
        setSearchError(err.response?.data?.message || 'Failed to load products. Please check your connection and try again.');
      } finally {
        setLoading(false);
      }
    };

    const debounceTimer = setTimeout(fetchProducts, 300);
    return () => clearTimeout(debounceTimer);
  }, [searchQuery, selectedCategory, sortBy]);

  const handleClearSelection = () => {
    setSelectedProducts([]);
    setSearchError('');
  };

  const handleSort = (event) => {
    setSortBy(event.target.value);
  };

  const handleRemoveProduct = (productId) => {
    setSelectedProducts(prevProducts => prevProducts.filter(p => p.id !== productId));
    setSearchError('');
  };

  const handleProductSelect = (productId) => {
    const product = productList.find(p => p.id === productId);
    if (!product) return;

    setSelectedProducts(prevProducts => {
      const isSelected = prevProducts.some(p => p.id === productId);
      if (isSelected) {
        return prevProducts.filter(p => p.id !== productId);
      } else {
        return [...prevProducts, {
          id: product.id,
          name: product.name,
          unit: product.unit,
          price: product.price,
          discountPrice: product.discountPrice,
          stock: product.stock,
          mainImageUrl: product.mainImageUrl,
          category: product.category
        }];
      }
    });
    setSearchError('');
  };

  return (
    <Box>
      {(searchError || error) && (
        <Alert severity="error">
          {error || searchError}
        </Alert>
      )}
      <Grid container spacing={2} sx={{ mb: 2 }}>
        <Grid item xs={12} sm={6}>
          <TextField
            label="Search Products"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            fullWidth
            disabled={loading || disabled}
            error={!!searchError}
            helperText={loading ? 'Searching...' : ''}
            InputProps={{
              startAdornment: loading && <CircularProgress size={20} sx={{ mr: 1 }} />
            }}
          />
        </Grid>
        <Grid item xs={12} sm={3}>
          <FormControl fullWidth disabled={loadingCategories || disabled}>
            <InputLabel>Category Filter</InputLabel>
            <Select
              value={selectedCategory}
              onChange={(e) => setSelectedCategory(e.target.value)}
              startAdornment={<FilterListIcon sx={{ mr: 1 }} />}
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
        <Grid item xs={12} sm={3}>
          <FormControl fullWidth disabled={disabled}>
            <InputLabel>Sort By</InputLabel>
            <Select
              value={sortBy}
              onChange={handleSort}
              startAdornment={<SortIcon sx={{ mr: 1 }} />}
            >
              <MenuItem value="name">Name</MenuItem>
              <MenuItem value="price">Price</MenuItem>
            </Select>
          </FormControl>
        </Grid>
      </Grid>

      <Stack direction="row" alignItems="center" justifyContent="space-between" sx={{ mb: 2 }}>
        <Typography variant="subtitle1" color="text.secondary">
          {selectedProducts.length > 0 
            ? `Selected Products (${selectedProducts.length})`
            : 'Available Products'}
        </Typography>
        {selectedProducts.length > 0 && (
          <Button
            startIcon={<ClearAllIcon />}
            onClick={handleClearSelection}
            disabled={disabled}
            size="small"
          >
            Clear All
          </Button>
        )}
      </Stack>

      {/* Product Grid */}
      {productList.length > 0 && (
        <DashboardProductList
          productList={productList}
          selectedProducts={selectedProducts}
          handleProductSelect={handleProductSelect}
          handleRemoveProduct={handleRemoveProduct}
        />
      )}
    </Box>
  );
};

ProductSearch.propTypes = {
  selectedProducts: PropTypes.array.isRequired,
  setSelectedProducts: PropTypes.func.isRequired,
  disabled: PropTypes.bool,
  error: PropTypes.string
};

export default ProductSearch;
