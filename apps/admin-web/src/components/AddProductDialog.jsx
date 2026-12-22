import React, { useState, useEffect, useCallback } from 'react';
import {
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Button,
  TextField,
  Grid,
  FormControlLabel,
  Switch,
  Tabs,
  Tab,
  Box,
  Chip,
  IconButton,
  Typography,
  Autocomplete
} from '@mui/material';
import AddIcon from '@mui/icons-material/Add';
import DeleteIcon from '@mui/icons-material/Delete';
import productsService from '../services/products.service';
import categoriesService from '../services/categories.service';
import { Product, BulkDiscount, LoyaltyPricing, ServingSizeInfo } from '../models/Product';

const TabPanel = ({ children, value, index, ...other }) => (
  <div
    role="tabpanel"
    hidden={value !== index}
    {...other}
  >
    {value === index && <Box sx={{ p: 3 }}>{children}</Box>}
  </div>
);

const AddProductDialog = ({ open, onClose, onSuccess, editingProduct }) => {
  const [activeTab, setActiveTab] = useState(0);
  const [categories, setCategories] = useState([]);
  const [selectedCategories, setSelectedCategories] = useState([]);
  const [loading, setLoading] = useState(false);
  const [formData, setFormData] = useState(new Product());
  const [images, setImages] = useState([]);
  const [mainImage, setMainImage] = useState(null);

  // Memoize categories fetch
  const fetchCategories = useCallback(() => {
    setLoading(true);
    categoriesService.getCategories()
      .then(data => {
        setCategories(data || []);
      })
      .catch(error => {
        console.error('Error fetching categories:', error);
      })
      .finally(() => {
        setLoading(false);
      });
  }, []);

  // Initialize form data and fetch categories if needed
  useEffect(() => {
    if (editingProduct) {
      // Set form data immediately
      setFormData(new Product(editingProduct));
      
      // Get categories from cache or fetch if needed
      const cachedData = categoriesService.getCachedData();
      if (cachedData && Array.isArray(cachedData)) {
        setCategories(cachedData);
        // Set selected categories from cache
        const selected = cachedData.filter(cat => 
          editingProduct.categoryIds?.includes(cat.id)
        );
        setSelectedCategories(selected);
      } else {
        // Fetch fresh data if cache is invalid or empty
        fetchCategories();
      }
    } else {
      setFormData(new Product());
      setSelectedCategories([]);
    }
  }, [editingProduct, fetchCategories]);

  // Update selected categories when categories change
  useEffect(() => {
    if (editingProduct && categories.length > 0) {
      const selected = categories.filter(cat => 
        editingProduct.categoryIds?.includes(cat.id)
      );
      setSelectedCategories(selected);
    }
  }, [categories, editingProduct]);

  const handleInputChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: type === 'checkbox' ? checked : value
    }));
  };

  const handleImageUpload = (e) => {
    const files = Array.from(e.target.files);
    setImages(prev => [...prev, ...files]);
  };

  const handleMainImageUpload = (e) => {
    const file = e.target.files[0];
    setMainImage(file);
  };

  const handleBulkDiscountAdd = () => {
    setFormData(prev => ({
      ...prev,
      bulkDiscounts: [...prev.bulkDiscounts, new BulkDiscount()]
    }));
  };

  const handleBulkDiscountRemove = (index) => {
    setFormData(prev => ({
      ...prev,
      bulkDiscounts: prev.bulkDiscounts.filter((_, i) => i !== index)
    }));
  };

  const handleBulkDiscountChange = (index, field, value) => {
    setFormData(prev => ({
      ...prev,
      bulkDiscounts: prev.bulkDiscounts.map((discount, i) => 
        i === index ? { ...discount, [field]: value } : discount
      )
    }));
  };

  const handleLoyaltyPricingAdd = () => {
    setFormData(prev => ({
      ...prev,
      loyaltyPricing: [...prev.loyaltyPricing, new LoyaltyPricing()]
    }));
  };

  const handleLoyaltyPricingRemove = (index) => {
    setFormData(prev => ({
      ...prev,
      loyaltyPricing: prev.loyaltyPricing.filter((_, i) => i !== index)
    }));
  };

  const handleServingSizeAdd = () => {
    setFormData(prev => ({
      ...prev,
      servingSizeInfo: [...prev.servingSizeInfo, new ServingSizeInfo()]
    }));
  };

  const handleServingSizeRemove = (index) => {
    setFormData(prev => ({
      ...prev,
      servingSizeInfo: prev.servingSizeInfo.filter((_, i) => i !== index)
    }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      const formDataObj = new FormData();
      
      // Append all product data
      Object.entries(formData).forEach(([key, value]) => {
        if (value !== null && value !== undefined) {
          if (Array.isArray(value)) {
            formDataObj.append(key, JSON.stringify(value));
          } else if (typeof value === 'object') {
            formDataObj.append(key, JSON.stringify(value));
          } else {
            formDataObj.append(key, value);
          }
        }
      });

      // Append images
      images.forEach(image => {
        formDataObj.append('images', image);
      });

      if (mainImage) {
        formDataObj.append('mainImage', mainImage);
      }

      if (editingProduct) {
        await productsService.editProduct(editingProduct.id, formDataObj);
      } else {
        await productsService.addProduct(formDataObj);
      }
      
      onSuccess?.();
      handleClose();
    } catch (err) {
      console.error(`Error ${editingProduct ? 'updating' : 'adding'} product:`, err);
    }
  };

  const handleClose = () => {
    setFormData(new Product());
    setImages([]);
    setMainImage(null);
    setActiveTab(0);
    onClose();
  };

  return (
    <Dialog open={open} onClose={handleClose} maxWidth="md" fullWidth>
      <DialogTitle>{editingProduct ? 'Edit Product' : 'Add New Product'}</DialogTitle>
      <form onSubmit={handleSubmit}>
        <DialogContent>
          <Tabs value={activeTab} onChange={(_, newValue) => setActiveTab(newValue)}>
            <Tab label="Basic Info" />
            <Tab label="Details" />
            <Tab label="Pricing" />
            <Tab label="Nutrition" />
            <Tab label="Images" />
          </Tabs>

          <TabPanel value={activeTab} index={0}>
            <Grid container spacing={2}>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="name"
                  label="Product Name"
                  value={formData.name}
                  onChange={handleInputChange}
                  fullWidth
                  required
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="sku"
                  label="SKU (Optional)"
                  value={formData.sku}
                  onChange={handleInputChange}
                  fullWidth
                  helperText="SKU will be generated automatically if not provided"
                />
              </Grid>
              <Grid item xs={12}>
                <TextField
                  name="keyFeature"
                  label="Key Feature"
                  value={formData.keyFeature}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12}>
                <TextField
                  name="description"
                  label="Description"
                  value={formData.description}
                  onChange={handleInputChange}
                  multiline
                  rows={4}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="brand"
                  label="Brand"
                  value={formData.brand}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12}>
                <Autocomplete
                  multiple
                  options={categories}
                  getOptionLabel={(option) => option.name}
                  value={selectedCategories}
                  onChange={(_, newValue) => {
                    setSelectedCategories(newValue);
                    setFormData(prev => ({
                      ...prev,
                      categoryIds: newValue.map(cat => cat.id),
                      categoryNames: newValue.map(cat => cat.name)
                    }));
                  }}
                  loading={loading}
                  renderInput={(params) => (
                    <TextField
                      {...params}
                      label="Categories"
                      placeholder="Select categories"
                      required
                    />
                  )}
                  renderTags={(value, getTagProps) =>
                    value.map((option, index) => {
                      const tagProps = getTagProps({ index });
                      // Remove key from tagProps as it's already handled by Chip
                      const { key, ...chipProps } = tagProps;
                      return (
                        <Chip
                          key={option.id}
                          label={option.name}
                          {...chipProps}
                        />
                      );
                    })
                  }
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="productType"
                  label="Product Type"
                  value={formData.productType}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
            </Grid>
          </TabPanel>

          <TabPanel value={activeTab} index={1}>
            <Grid container spacing={2}>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="unit"
                  label="Unit"
                  value={formData.unit}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="dimensions"
                  label="Dimensions"
                  value={formData.dimensions}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12}>
                <TextField
                  name="ingredients"
                  label="Ingredients"
                  value={formData.ingredients}
                  onChange={handleInputChange}
                  multiline
                  rows={3}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="shelfLife"
                  label="Shelf Life"
                  value={formData.shelfLife}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="warranty"
                  label="Warranty"
                  value={formData.warranty}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12}>
                <TextField
                  name="returnPolicy"
                  label="Return Policy"
                  value={formData.returnPolicy}
                  onChange={handleInputChange}
                  multiline
                  rows={2}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="countryOfOrigin"
                  label="Country of Origin"
                  value={formData.countryOfOrigin}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12}>
                <FormControlLabel
                  control={
                    <Switch
                      checked={formData.isActive}
                      onChange={handleInputChange}
                      name="isActive"
                    />
                  }
                  label="Active Product"
                />
              </Grid>
            </Grid>
          </TabPanel>

          <TabPanel value={activeTab} index={2}>
            <Grid container spacing={2}>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="price"
                  label="Price"
                  value={formData.price}
                  onChange={handleInputChange}
                  fullWidth
                  required
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="discountPrice"
                  label="Discount Price"
                  value={formData.discountPrice}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="stock"
                  label="Stock"
                  type="number"
                  value={formData.stock}
                  onChange={handleInputChange}
                  fullWidth
                  required
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  name="taxRate"
                  label="Tax Rate (%)"
                  type="number"
                  value={formData.taxRate}
                  onChange={handleInputChange}
                  fullWidth
                />
              </Grid>
              
              {/* Bulk Discounts */}
              <Grid item xs={12}>
                <Box sx={{ mb: 2 }}>
                  <Typography variant="subtitle1">Bulk Discounts</Typography>
                  {formData.bulkDiscounts.map((discount, index) => (
                    <Box key={index} sx={{ display: 'flex', gap: 2, mb: 2 }}>
                      <TextField
                        label="Min Quantity"
                        type="number"
                        value={discount.minQuantity}
                        onChange={(e) => handleBulkDiscountChange(index, 'minQuantity', e.target.value)}
                        size="small"
                      />
                      <TextField
                        label="Discount %"
                        type="number"
                        value={discount.discountPercentage}
                        onChange={(e) => handleBulkDiscountChange(index, 'discountPercentage', e.target.value)}
                        size="small"
                      />
                      <IconButton onClick={() => handleBulkDiscountRemove(index)}>
                        <DeleteIcon />
                      </IconButton>
                    </Box>
                  ))}
                  <Button startIcon={<AddIcon />} onClick={handleBulkDiscountAdd}>
                    Add Bulk Discount
                  </Button>
                </Box>
              </Grid>
            </Grid>
          </TabPanel>

          <TabPanel value={activeTab} index={3}>
            <Grid container spacing={2}>
              {formData.servingSizeInfo.map((info, index) => (
                <Grid item xs={12} key={index}>
                  <Box sx={{ border: 1, borderColor: 'divider', p: 2, mb: 2 }}>
                    <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 2 }}>
                      <TextField
                        label="Serving Size"
                        value={info.servingSize}
                        onChange={(e) => {
                          const newInfo = [...formData.servingSizeInfo];
                          newInfo[index].servingSize = e.target.value;
                          setFormData(prev => ({ ...prev, servingSizeInfo: newInfo }));
                        }}
                        size="small"
                      />
                      <IconButton onClick={() => handleServingSizeRemove(index)}>
                        <DeleteIcon />
                      </IconButton>
                    </Box>
                    <Grid container spacing={2}>
                      {Object.entries(info.nutritionalValue).map(([key, value]) => (
                        <Grid item xs={12} sm={6} key={key}>
                          <TextField
                            label={key.charAt(0).toUpperCase() + key.slice(1)}
                            value={value}
                            onChange={(e) => {
                              const newInfo = [...formData.servingSizeInfo];
                              newInfo[index].nutritionalValue[key] = e.target.value;
                              setFormData(prev => ({ ...prev, servingSizeInfo: newInfo }));
                            }}
                            fullWidth
                            size="small"
                          />
                        </Grid>
                      ))}
                    </Grid>
                  </Box>
                </Grid>
              ))}
              <Grid item xs={12}>
                <Button startIcon={<AddIcon />} onClick={handleServingSizeAdd}>
                  Add Serving Size Info
                </Button>
              </Grid>
            </Grid>
          </TabPanel>

          <TabPanel value={activeTab} index={4}>
            <Grid container spacing={2}>
              <Grid item xs={12}>
                <Typography variant="subtitle1">Main Image</Typography>
                <Box sx={{ mb: 2 }}>
                  <Typography variant="subtitle1">Main Image</Typography>
                <Box sx={{ mb: 2 }}>
                  <Typography variant="subtitle1">Main Image</Typography>
                  <TextField
                    type="file"
                    onChange={handleMainImageUpload}
                    fullWidth
                    inputProps={{
                      accept: 'image/*'
                    }}
                  />
                  {mainImage && (
                    <ImageWithFallback
                      src={URL.createObjectURL(mainImage)}
                      alt="Main Product Preview"
                      width="100%"
                      height={200}
                      objectFit="cover"
                      containerProps={{
                        sx: {
                          borderRadius: 1,
                          mt: 1
                        }
                      }}
                    />
                  )}
                </Box>
                  {mainImage && (
                    <ImageWithFallback
                      src={URL.createObjectURL(mainImage)}
                      alt="Main Product Preview"
                      width="100%"
                      height={200}
                      objectFit="cover"
                      containerProps={{
                        sx: {
                          borderRadius: 1,
                          mt: 1
                        }
                      }}
                    />
                  )}
                </Box>
              </Grid>
              <Grid item xs={12}>
                <Typography variant="subtitle1">Additional Images</Typography>
                <TextField
                  type="file"
                  onChange={handleImageUpload}
                  fullWidth
                  inputProps={{
                    accept: 'image/*',
                    multiple: true
                  }}
                />
              </Grid>
              <Grid item xs={12}>
                <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 1 }}>
                  {images.map((image, index) => (
                    <Chip
                      key={index}
                      label={image.name}
                      onDelete={() => setImages(prev => prev.filter((_, i) => i !== index))}
                    />
                  ))}
                </Box>
              </Grid>
            </Grid>
          </TabPanel>
        </DialogContent>
        <DialogActions>
          <Button onClick={handleClose}>Cancel</Button>
          <Button type="submit" variant="contained" color="primary">
            {editingProduct ? 'Update' : 'Add'} Product
          </Button>
        </DialogActions>
      </form>
    </Dialog>
  );
};

export default AddProductDialog;
