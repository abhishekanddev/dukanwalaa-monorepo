import React, { useState, useEffect } from 'react';
import { useTheme } from '@mui/material/styles';
import { alpha } from '@mui/material';
import PropTypes from 'prop-types';
import {
  Card,
  CardContent,
  Typography,
  Box,
  IconButton,
  Chip,
  Tooltip,
  Stack,
  Select,
  MenuItem,
  FormControl,
  Button,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions
} from '@mui/material';
import EditIcon from '@mui/icons-material/Edit';
import DeleteIcon from '@mui/icons-material/Delete';
import VisibilityIcon from '@mui/icons-material/Visibility';
import VisibilityOffIcon from '@mui/icons-material/VisibilityOff';
import CategoryIcon from '@mui/icons-material/Category';
import ImageWithFallback from '../common/ImageWithFallback';
import categoriesService from '../../services/categories.service';
import productsService from '../../services/products.service';

const ProductCard = ({ 
  product, 
  onEdit, 
  onDelete, 
  onToggleVisibility,
  onCategoryUpdate
}) => {
  const theme = useTheme();
  const [categories, setCategories] = useState([]);
  const [selectedCategories, setSelectedCategories] = useState(product.categoryIds || []);
  const [openCategoryDialog, setOpenCategoryDialog] = useState(false);
  const [updating, setUpdating] = useState(false);

  const {
    name,
    price,
    discountPrice,
    mainImageUrl,
    description,
    stock,
    isActive,
    categoryNames = []
  } = product;

  const displayPrice = discountPrice || price;
  const hasDiscount = discountPrice && discountPrice < price;

  useEffect(() => {
    const loadCategories = async () => {
      try {
        const data = await categoriesService.getCategories();
        setCategories(data);
      } catch (err) {
        console.error('Error loading categories:', err);
      }
    };
    loadCategories();
  }, []);

  const handleCategoryChange = (event) => {
    setSelectedCategories(event.target.value);
  };

  const handleUpdateCategories = async () => {
    try {
      setUpdating(true);
      
      // Get category names for selected categories
      const selectedCategoryNames = selectedCategories.map(id => {
        const category = categories.find(c => c.id === id);
        return category ? category.name : '';
      }).filter(name => name); // Remove any empty names

      // Keep all existing product data and update categories
      const updatedProduct = {
        ...product,
        categoryIDs: selectedCategories,
        categoryNames: selectedCategoryNames,
        // Ensure correct field names
        discountedPrice: product.discountPrice,
        // Remove any computed or unnecessary fields
        id: undefined,
        _id: undefined,
        createdAt: undefined,
        updatedAt: undefined
      };
      
      await productsService.editProduct(product.id, updatedProduct);
      onCategoryUpdate(product.id, selectedCategories);
      setOpenCategoryDialog(false);
    } catch (err) {
      console.error('Error updating categories:', err);
    } finally {
      setUpdating(false);
    }
  };

  return (
    <>
      <Card 
        sx={{ 
          display: 'flex',
          flexDirection: 'column',
          height: '100%',
          opacity: isActive ? 1 : 0.7,
          position: 'relative',
          transition: 'all 0.3s ease-in-out',
          '&:hover': {
            transform: 'translateY(-4px)',
            boxShadow: theme.shadows[8],
            '& .quick-actions': {
              opacity: 1
            },
            '& .product-image': {
              transform: 'scale(1.05)'
            }
          }
        }}
      >
        {hasDiscount && (
          <Box
            sx={{
              position: 'absolute',
              top: 16,
              right: 16,
              bgcolor: 'error.main',
              color: 'white',
              borderRadius: '12px',
              px: 2,
              py: 0.5,
              zIndex: 1,
              fontWeight: 'bold',
              boxShadow: theme.shadows[2]
            }}
          >
            {Math.round(((price - discountPrice) / price) * 100)}% OFF
          </Box>
        )}
        <Box sx={{ position: 'relative', overflow: 'hidden', height: 250 }}>
          <ImageWithFallback
            src={mainImageUrl || ''}
            alt={name}
            height={250}
            objectFit="contain"
            containerProps={{
              className: "product-image",
              sx: {
                transition: 'transform 0.3s ease-in-out',
                width: '100%'
              }
            }}
          />
          <Box
            className="quick-actions"
            sx={{
              position: 'absolute',
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              bgcolor: 'rgba(0, 0, 0, 0.5)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              opacity: 0,
              transition: 'opacity 0.3s ease-in-out'
            }}
          >
            <Box sx={{ display: 'flex', gap: 1 }}>
              <Tooltip title="Edit Product">
                <IconButton 
                  size="small" 
                  onClick={() => onEdit(product)}
                  sx={{ 
                    color: 'white',
                    bgcolor: 'rgba(255, 255, 255, 0.1)',
                    '&:hover': { bgcolor: 'rgba(255, 255, 255, 0.2)' }
                  }}
                >
                  <EditIcon />
                </IconButton>
              </Tooltip>
              <Tooltip title={isActive ? 'Hide Product' : 'Show Product'}>
                <IconButton 
                  size="small" 
                  onClick={() => onToggleVisibility(product)}
                  sx={{ 
                    color: 'white',
                    bgcolor: 'rgba(255, 255, 255, 0.1)',
                    '&:hover': { bgcolor: 'rgba(255, 255, 255, 0.2)' }
                  }}
                >
                  {isActive ? <VisibilityIcon /> : <VisibilityOffIcon />}
                </IconButton>
              </Tooltip>
              <Tooltip title="Delete Product">
                <IconButton 
                  size="small" 
                  onClick={() => onDelete(product)}
                  sx={{ 
                    color: 'white',
                    bgcolor: 'rgba(255, 255, 255, 0.1)',
                    '&:hover': { bgcolor: 'rgba(255, 255, 255, 0.2)' }
                  }}
                >
                  <DeleteIcon />
                </IconButton>
              </Tooltip>
            </Box>
          </Box>
        </Box>
        <CardContent sx={{ flexGrow: 1, p: 2.5 }}>
          <Box sx={{ mb: 2.5 }}>
            <Typography 
              variant="h6" 
              sx={{ 
                fontWeight: 600,
                mb: 1,
                overflow: 'hidden',
                textOverflow: 'ellipsis',
                display: '-webkit-box',
                WebkitLineClamp: 2,
                WebkitBoxOrient: 'vertical',
                lineHeight: 1.3,
                height: '2.6em'
              }}
              title={name}
            >
              {name}
            </Typography>
            <Box sx={{ display: 'flex', alignItems: 'baseline', gap: 1, mb: 1.5 }}>
              <Typography 
                variant="h6" 
                color="primary" 
                sx={{ 
                  fontWeight: 700,
                  fontSize: '1.25rem'
                }}
              >
                ₹{displayPrice}
              </Typography>
              {hasDiscount && (
                <Typography 
                  variant="body1" 
                  color="text.secondary" 
                  sx={{ 
                    textDecoration: 'line-through',
                    fontWeight: 500
                  }}
                >
                  ₹{price}
                </Typography>
              )}
            </Box>
            <Typography 
              variant="body2" 
              color="text.secondary"
              sx={{
                display: '-webkit-box',
                WebkitLineClamp: 2,
                WebkitBoxOrient: 'vertical',
                overflow: 'hidden',
                mb: 2,
                lineHeight: 1.5,
                height: '3em'
              }}
            >
              {description}
            </Typography>
          </Box>

          <Stack 
            direction="row" 
            spacing={0.5} 
            sx={{ 
              mb: 2,
              flexWrap: 'wrap',
              gap: 0.5
            }}
          >
            {categoryNames.map((category, index) => (
              <Chip
                key={index}
                label={category}
                size="small"
                variant="outlined"
                sx={{ 
                  borderRadius: '6px',
                  '& .MuiChip-label': {
                    px: 1
                  }
                }}
              />
            ))}
          </Stack>

          <Box 
            sx={{ 
              mt: 'auto',
              pt: 2,
              borderTop: 1,
              borderColor: 'divider',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between'
            }}
          >
            <Chip
              label={`Stock: ${stock}`}
              color={stock > 0 ? 'success' : 'error'}
              size="small"
              sx={{ 
                borderRadius: '6px',
                fontWeight: 500
              }}
            />
            <Tooltip title="Update Categories">
              <IconButton 
                size="small" 
                onClick={() => setOpenCategoryDialog(true)}
                sx={{ 
                  color: 'action.active',
                  '&:hover': { 
                    color: 'primary.main',
                    bgcolor: alpha(theme.palette.primary.main, 0.1)
                  }
                }}
              >
                <CategoryIcon />
              </IconButton>
            </Tooltip>
          </Box>
        </CardContent>
      </Card>

      {/* Category Update Dialog */}
      <Dialog 
        open={openCategoryDialog} 
        onClose={() => !updating && setOpenCategoryDialog(false)}
        maxWidth="sm"
        fullWidth
        PaperProps={{
          sx: {
            borderRadius: 2,
            boxShadow: theme.shadows[8]
          }
        }}
      >
        <DialogTitle sx={{ pb: 2, borderBottom: 1, borderColor: 'divider' }}>
          Update Categories for {name}
        </DialogTitle>
        <DialogContent sx={{ py: 3 }}>
          <FormControl fullWidth>
            <Select
              multiple
              value={selectedCategories}
              onChange={handleCategoryChange}
              renderValue={(selected) => (
                <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 0.5 }}>
                  {selected.map((value) => {
                    const category = categories.find(c => c.id === value);
                    return (
                      <Chip 
                        key={value} 
                        label={category ? category.name : value} 
                        size="small"
                        sx={{ borderRadius: 1 }}
                      />
                    );
                  })}
                </Box>
              )}
              sx={{
                '& .MuiOutlinedInput-notchedOutline': {
                  borderColor: 'divider'
                }
              }}
            >
              {categories.map((category) => (
                <MenuItem key={category.id} value={category.id}>
                  {category.name}
                </MenuItem>
              ))}
            </Select>
          </FormControl>
        </DialogContent>
        <DialogActions sx={{ px: 3, py: 2, borderTop: 1, borderColor: 'divider' }}>
          <Button 
            onClick={() => setOpenCategoryDialog(false)}
            disabled={updating}
            variant="outlined"
            sx={{ minWidth: 100 }}
          >
            Cancel
          </Button>
          <Button 
            onClick={handleUpdateCategories}
            variant="contained"
            disabled={updating}
            sx={{ 
              minWidth: 100,
              bgcolor: 'primary.main',
              color: 'white',
              '&:hover': {
                bgcolor: 'primary.dark'
              }
            }}
          >
            {updating ? 'Updating...' : 'Update'}
          </Button>
        </DialogActions>
      </Dialog>
    </>
  );
};

ProductCard.propTypes = {
  product: PropTypes.shape({
    id: PropTypes.string.isRequired,
    name: PropTypes.string.isRequired,
    price: PropTypes.oneOfType([PropTypes.string, PropTypes.number]).isRequired,
    discountPrice: PropTypes.oneOfType([PropTypes.string, PropTypes.number]),
    mainImageUrl: PropTypes.string,
    description: PropTypes.string,
    stock: PropTypes.number.isRequired,
    isActive: PropTypes.bool,
    categoryNames: PropTypes.arrayOf(PropTypes.string),
    categoryIds: PropTypes.arrayOf(PropTypes.string)
  }).isRequired,
  onEdit: PropTypes.func.isRequired,
  onDelete: PropTypes.func.isRequired,
  onToggleVisibility: PropTypes.func.isRequired,
  onCategoryUpdate: PropTypes.func.isRequired
};

export default ProductCard;
