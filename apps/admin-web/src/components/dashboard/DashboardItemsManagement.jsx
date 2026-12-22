import React from 'react';
import {
  Card,
  CardContent,
  Typography,
  Grid,
  Box,
  Button,
  IconButton,
  useTheme,
  useMediaQuery,
  Tooltip,
  Chip
} from '@mui/material';
import ImageWithFallback from '../common/ImageWithFallback';
import DashboardProductRow from './DashboardProductRow';
import {
  Add as AddIcon,
  Delete as DeleteIcon,
  Edit as EditIcon,
  Visibility as VisibilityIcon
} from '@mui/icons-material';

const ProductCard = ({ product, onEdit, onDelete, onView }) => {
  const theme = useTheme();
  
  return (
    <Card 
      sx={{ 
        height: '100%',
        display: 'flex',
        flexDirection: 'column',
        '&:hover': {
          boxShadow: theme.shadows[4]
        },
        transition: 'box-shadow 0.3s ease-in-out'
      }}
    >
      <Box 
        sx={{ 
          position: 'relative',
          paddingTop: '75%', // 4:3 aspect ratio
          overflow: 'hidden'
        }}
      >
        <ImageWithFallback
          src= {product.mainImageUrl}
        
          alt={product.name}
          containerProps={{
            sx: {
              position: 'absolute',
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              width: '100%',
              height: '100%',
              overflow: 'hidden'
            }
          }}
        />
        <Box
          sx={{
            position: 'absolute',
            top: 0,
            right: 0,
            p: 0.5,
            display: 'flex',
            gap: 0.5,
            background: 'rgba(255, 255, 255, 0.9)',
            borderBottomLeftRadius: theme.shape.borderRadius
          }}
        >
          <Tooltip title="View Details">
            <IconButton size="small" onClick={() => onView(product)} color="info">
              <VisibilityIcon fontSize="small" />
            </IconButton>
          </Tooltip>
          <Tooltip title="Edit Product">
            <IconButton size="small" onClick={() => onEdit(product)} color="primary">
              <EditIcon fontSize="small" />
            </IconButton>
          </Tooltip>
          <Tooltip title="Remove from Dashboard">
            <IconButton size="small" onClick={() => onDelete(product)} color="error">
              <DeleteIcon fontSize="small" />
            </IconButton>
          </Tooltip>
        </Box>
        {product.outOfStock && (
          <Chip
            label="Out of Stock"
            color="error"
            size="small"
            sx={{
              position: 'absolute',
              bottom: 8,
              left: 8,
              bgcolor: 'rgba(211, 47, 47, 0.9)'
            }}
          />
        )}
      </Box>
      <CardContent sx={{ flexGrow: 1, pt: 1 }}>
        <Typography variant="subtitle1" component="h3" noWrap title={product.name}>
          {product.name}
        </Typography>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mt: 1 }}>
          <Typography variant="body2" color="text.secondary">
            Category: {product.category}
          </Typography>
          <Typography variant="subtitle2" color="primary">
            ₹{product.price}
          </Typography>
        </Box>
      </CardContent>
    </Card>
  );
};

const DashboardItemsManagement = ({ 
  items = [], 
  onAddItem, 
  onEditItem, 
  onDeleteItem,
  onViewProduct 
}) => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));

  return (
    <Box>
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
        <Typography variant="h6" component="h2">
          Dashboard Items
        </Typography>
        <Button
          variant="contained"
          startIcon={<AddIcon />}
          onClick={onAddItem}
          size={isMobile ? 'small' : 'medium'}
        >
          Add Dashboard Item
        </Button>
      </Box>

      {items.map((item) => (
        <Card key={item.id} sx={{ mb: 3 }}>
          <CardContent>
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
              <Typography variant="h6" component="h3">
                {item.title}
              </Typography>
              <Box>
                <IconButton onClick={() => onEditItem(item)} color="primary">
                  <EditIcon />
                </IconButton>
                <IconButton onClick={() => onDeleteItem(item)} color="error">
                  <DeleteIcon />
                </IconButton>
              </Box>
            </Box>

            <Grid container spacing={2}>
              {item.products.map((product) => (
                <Grid item xs={12} sm={6} md={4} lg={3} key={product.id}>
                            <DashboardProductRow
                              key={product.id}
                              product={product}
                           />
                  {/* <ProductCard
                    product={product}
                    onEdit={() => onEditItem(item)}
                    onDelete={() => onDeleteItem(item)}
                    onView={onViewProduct}
                  /> */}
                </Grid>
              ))}
              {item.products.length === 0 && (
                <Grid item xs={12}>
                  <Box 
                    sx={{ 
                      textAlign: 'center', 
                      py: 4,
                      bgcolor: theme.palette.grey[50],
                      borderRadius: 1
                    }}
                  >
                    <Typography color="text.secondary">
                      No products added to this dashboard item yet
                    </Typography>
                  </Box>
                </Grid>
              )}
            </Grid>
          </CardContent>
        </Card>
      ))}
      
      {items.length === 0 && (
        <Card>
          <CardContent>
            <Box 
              sx={{ 
                textAlign: 'center', 
                py: 4,
                bgcolor: theme.palette.grey[50],
                borderRadius: 1
              }}
            >
              <Typography color="text.secondary">
                No dashboard items added yet
              </Typography>
              <Button
                variant="outlined"
                startIcon={<AddIcon />}
                onClick={onAddItem}
                sx={{ mt: 2 }}
              >
                Add Your First Dashboard Item
              </Button>
            </Box>
          </CardContent>
        </Card>
      )}
    </Box>
  );
};

export default DashboardItemsManagement;


<environment_details>
# VSCode Visible Files
C:/Users/deali/AppData/Local/Programs/Microsoft VS Code/DashboardItemsManagement.jsx
src/components/dashboard/DashboardItemsManagement.jsx

# VSCode Open Tabs
src/services/customers.service.js
src/pages/Login.jsx
src/services/api.service.js
.env
src/services/upload.service.js
src/components/categories/AddCategoryDialog.jsx
src/components/products/ProductSearch.jsx
src/config/api.config.js
src/services/dashboard.service.js
src/components/products/AddDashboardProductDialog.jsx
src/components/dashboard/VendorDetailsCard.jsx
src/components/common/ImageWithFallback.jsx
src/components/orders/OrderList.jsx
src/pages/Dashboard.jsx
src/components/dashboard/CategoriesManagement.jsx
src/components/QuickActions.jsx
.env.example
src/services/orders.service.js
src/components/products/ProductGrid.jsx
src/services/products.service.js
src/pages/ProductManagement.jsx
src/components/products/ProductCard.jsx
src/services/categories.service.js
src/pages/OrderManagement.jsx
src/components/Container.jsx
src/components/Layout.jsx
src/components/ErrorBoundary.jsx
src/models/Order.js
src/models/Product.js
src/components/common/ErrorAlert.jsx
src/components/common/LoadingOverlay.jsx
src/components/AddProductDialog.jsx
src/components/OrderTrendChart.jsx
src/pages/AddProduct.jsx
src/App.jsx
src/utils/chart.jsx
src/utils/orders.jsx
src/utils/deposits.jsx
src/utils/title.jsx
src/utils/listItems.jsx
</environment_details>