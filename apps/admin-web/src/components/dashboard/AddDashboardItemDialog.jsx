import React, { useState, useEffect } from 'react';
import PropTypes from 'prop-types';
import {
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  TextField,
  Button,
  Box,
  Alert,
  CircularProgress,
  Stack,
  Typography,
  Divider
} from '@mui/material';
import InfoIcon from '@mui/icons-material/Info';
import dashboardService from '../../services/dashboard.service';
import ProductSearch from '../products/ProductSearch';

const AddDashboardItemDialog = ({ open, item, onClose, onSuccess }) => {
  const [title, setTitle] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [selectedProducts, setSelectedProducts] = useState([]);

  // Reset form and populate with item data when dialog opens
  useEffect(() => {
    if (open) {
      if (item) {
        setTitle(item.title || '');
        setSelectedProducts(item.products || []);
      } else {
        setTitle('');
        setSelectedProducts([]);
      }
      setError('');
    }
  }, [open, item]);

  const handleSubmit = async () => {
    if (!title.trim()) {
      setError('Please enter a title');
      return;
    }

    if (selectedProducts.length === 0) {
      setError('Please select at least one product');
      return;
    }

    try {
      setLoading(true);
      setError('');
      
      const products = selectedProducts.map(product => ({
        id: product.id,
        name: product.name,
        unit: product.unit,
        price: product.price,
        discountPrice: product.discountPrice,
        stock: product.stock,
        mainImageUrl: product.mainImageUrl
      }));

      let response;
      if (item) {
        // Edit existing item
        response = await dashboardService.editDashboardItem(item.id, {
          title: title.trim(),
          products
        });
      } else {
        // Create new item
        response = await dashboardService.addDashboardItem({
          title: title.trim(),
          products
        });
      }

      if (response.status) {
        onSuccess(response.data);
        handleClose();
      } else {
        setError(response.message || `Failed to ${item ? 'update' : 'create'} dashboard item`);
      }
    } catch (err) {
      setError(err.message || `Failed to ${item ? 'update' : 'create'} dashboard item`);
    } finally {
      setLoading(false);
    }
  };

  const handleClose = () => {
    if (!loading) {
      setTitle('');
      setSelectedProducts([]);
      setError('');
      onClose();
    }
  };

  const isEdit = Boolean(item);

  return (
    <Dialog 
      open={open} 
      onClose={handleClose}
      maxWidth="sm"
      fullWidth
      PaperProps={{
        sx: { 
          borderRadius: 2,
          maxHeight: '90vh'
        }
      }}
    >
      <DialogTitle>
        <Stack direction="row" alignItems="center" spacing={1}>
          <Typography variant="h6">
            {isEdit ? 'Edit Dashboard Item' : 'Add New Dashboard Item'}
          </Typography>
          <InfoIcon color="action" sx={{ fontSize: 20 }} />
        </Stack>
        <Typography variant="caption" color="text.secondary" sx={{ mt: 0.5 }}>
          {isEdit 
            ? 'Update the dashboard item by modifying products and title'
            : 'Create a new dashboard item by selecting products and providing a title'
          }
        </Typography>
      </DialogTitle>
      <Divider />

      <DialogContent sx={{ pt: 3, minHeight: 400 }}>
        {error && (
          <Alert 
            severity="error" 
            onClose={() => setError('')}
            sx={{ mb: 2 }}
          >
            {error}
          </Alert>
        )}
        <Stack spacing={3}>
          <TextField
            autoFocus
            label="Dashboard Item Title"
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            fullWidth
            required
            disabled={loading}
          />
          
          <ProductSearch 
            selectedProducts={selectedProducts}
            setSelectedProducts={setSelectedProducts}
            disabled={loading}
          />
        </Stack>
      </DialogContent>

      <DialogActions sx={{ px: 3, py: 2, borderTop: 1, borderColor: 'divider' }}>
        <Button 
          onClick={handleClose} 
          disabled={loading}
          variant="outlined"
        >
          Cancel
        </Button>
        <Button
          onClick={handleSubmit}
          variant="contained"
          disabled={loading || !title || selectedProducts.length === 0}
          startIcon={loading && <CircularProgress size={20} />}
        >
          {loading 
            ? (isEdit ? 'Updating...' : 'Creating...') 
            : (isEdit ? 'Update Dashboard Item' : 'Create Dashboard Item')
          }
        </Button>
      </DialogActions>
    </Dialog>
  );
};

AddDashboardItemDialog.propTypes = {
  open: PropTypes.bool.isRequired,
  item: PropTypes.shape({
    id: PropTypes.string.isRequired,
    title: PropTypes.string.isRequired,
    products: PropTypes.arrayOf(
      PropTypes.shape({
        id: PropTypes.string.isRequired,
        name: PropTypes.string.isRequired,
        price: PropTypes.oneOfType([PropTypes.string, PropTypes.number]).isRequired,
        discountPrice: PropTypes.oneOfType([PropTypes.string, PropTypes.number]),
        unit: PropTypes.string.isRequired,
        mainImageUrl: PropTypes.string,
      })
    ).isRequired,
  }),
  onClose: PropTypes.func.isRequired,
  onSuccess: PropTypes.func.isRequired
};

export default AddDashboardItemDialog;
