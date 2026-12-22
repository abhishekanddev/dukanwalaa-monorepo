import React, { useState, useEffect } from 'react';
import {
  Card,
  CardContent,
  Typography,
  Grid,
  IconButton,
  Box,
  Button,
  useTheme,
  useMediaQuery,
  Tooltip,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  TextField,
  Avatar,
  Stack,
  Alert,
  CircularProgress
} from '@mui/material';
import {
  Add as AddIcon,
  Edit as EditIcon,
  Delete as DeleteIcon
} from '@mui/icons-material';
import authService from '../../services/auth.service';

const CategoryCard = ({ category, onEdit, onDelete }) => {
  const theme = useTheme();
  
  return (
    <Box
      sx={{ 
        bgcolor: 'background.paper',
        '&:hover': {
          bgcolor: 'action.hover'
        },
        p: 1,
        borderRadius: 1,
      }}
    >
      <Stack spacing={1} alignItems="center">
        <Box sx={{ position: 'relative' }}>
          <Avatar 
            src={category.imageUrl || category.image || ''}
            alt={category.name}
            variant="rounded"
            sx={{ 
              width: 80, 
              height: 80,
              fontSize: '1.75rem',
              bgcolor: `hsl(${category.name.split('').reduce((acc, char) => acc + char.charCodeAt(0), 0) % 360}, 70%, 50%)`,
              '& img': {
                objectFit: 'cover'
              }
            }}
          >
            {category.name.charAt(0).toUpperCase()}
          </Avatar>
          <Box sx={{ 
            position: 'absolute',
            top: -8,
            right: -8,
            display: 'flex',
            gap: 0.5
          }}>
            <Tooltip title="Edit Category">
              <IconButton 
                size="small" 
                onClick={() => onEdit(category)} 
                color="primary"
                sx={{ 
                  bgcolor: 'background.paper',
                  boxShadow: 1,
                  '&:hover': { bgcolor: 'background.paper' }
                }}
              >
                <EditIcon fontSize="small" />
              </IconButton>
            </Tooltip>
            <Tooltip title="Delete Category">
              <IconButton 
                size="small" 
                onClick={() => onDelete(category)} 
                color="error"
                sx={{ 
                  bgcolor: 'background.paper',
                  boxShadow: 1,
                  '&:hover': { bgcolor: 'background.paper' }
                }}
              >
                <DeleteIcon fontSize="small" />
              </IconButton>
            </Tooltip>
          </Box>
        </Box>
        <Typography variant="body2" noWrap align="center" sx={{ maxWidth: '100%' }}>
          {category.name}
        </Typography>
      </Stack>
    </Box>
  );
};

const EditCategoryDialog = ({ open, category, onClose, onSave }) => {
  const [name, setName] = useState('');
  const [imageUrl, setImageUrl] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    if (open) {
      setName(category?.name || '');
      setImageUrl(category?.imageUrl || category?.image || '');
      setError('');
    }
  }, [open, category]);

  const handleSave = async () => {
    try {
      setLoading(true);
      setError('');

      const vendorId = authService.getVendorId();
      if (!vendorId) {
        throw new Error('Vendor ID not found. Please login again.');
      }

      const categoryData = {
        vendorId,
        name: name.trim(),
        imageUrl: imageUrl.trim()
      };

      await onSave(categoryData);
      handleClose();
    } catch (err) {
      setError(err.message || 'Failed to save category');
    } finally {
      setLoading(false);
    }
  };

  const handleClose = () => {
    if (!loading) {
      setName('');
      setImageUrl('');
      setError('');
      onClose();
    }
  };

  return (
    <Dialog open={open} onClose={handleClose} maxWidth="sm" fullWidth>
      <DialogTitle>
        {category ? 'Edit Category' : 'Add Category'}
      </DialogTitle>
      <DialogContent>
        <Box sx={{ pt: 2, display: 'flex', flexDirection: 'column', gap: 2 }}>
          {error && (
            <Alert severity="error" onClose={() => setError('')}>
              {error}
            </Alert>
          )}
          <TextField
            label="Category Name"
            fullWidth
            value={name}
            onChange={(e) => setName(e.target.value)}
            required
            disabled={loading}
          />
          <TextField
            label="Image URL"
            fullWidth
            value={imageUrl}
            onChange={(e) => setImageUrl(e.target.value)}
            helperText="Enter the URL of the category image"
            required
            disabled={loading}
          />
          {imageUrl && (
            <Box sx={{ display: 'flex', justifyContent: 'center' }}>
              <Avatar
                src={imageUrl}
                alt="Category preview"
                variant="rounded"
                sx={{ 
                  width: 80,
                  height: 80,
                  '& img': {
                    objectFit: 'cover'
                  }
                }}
              />
            </Box>
          )}
        </Box>
      </DialogContent>
      <DialogActions>
        <Button onClick={handleClose} disabled={loading}>
          Cancel
        </Button>
        <Button 
          onClick={handleSave} 
          variant="contained" 
          disabled={loading || !name.trim() || !imageUrl.trim()}
          startIcon={loading && <CircularProgress size={20} />}
        >
          {loading ? 'Saving...' : 'Save'}
        </Button>
      </DialogActions>
    </Dialog>
  );
};

const CategoriesManagement = ({ categories = [], onAddCategory, onEditCategory, onDeleteCategory }) => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));
  const [editDialog, setEditDialog] = useState({ open: false, category: null });

  const handleAddClick = () => {
    setEditDialog({ open: true, category: null });
  };

  const handleEditClick = (category) => {
    setEditDialog({ open: true, category });
  };

  const handleSaveCategory = async (categoryData) => {
    if (editDialog.category?.id) {
      await onEditCategory(editDialog.category.id, categoryData);
    } else {
      await onAddCategory(categoryData);
    }
  };

  return (
    <Card sx={{ mb: 3 }}>
      <CardContent>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
          <Typography variant="h6" component="h2">
            Categories
          </Typography>
          <Button
            variant="contained"
            startIcon={<AddIcon />}
            onClick={handleAddClick}
            size={isMobile ? 'small' : 'medium'}
          >
            Add Category
          </Button>
        </Box>

        <Box sx={{ 
          maxHeight: '60vh', 
          overflowY: 'auto',
          '&::-webkit-scrollbar': {
            width: '8px',
          },
          '&::-webkit-scrollbar-track': {
            backgroundColor: 'action.hover',
            borderRadius: 1,
          },
          '&::-webkit-scrollbar-thumb': {
            backgroundColor: 'action.selected',
            borderRadius: 1,
          }
        }}>
          <Grid container spacing={2}>
            {categories.map((category) => (
              <Grid item xs={4} sm={3} md={2} key={category.id}>
                <CategoryCard
                  category={category}
                  onEdit={handleEditClick}
                  onDelete={onDeleteCategory}
                />
              </Grid>
            ))}
          </Grid>
        </Box>

        <EditCategoryDialog
          open={editDialog.open}
          category={editDialog.category}
          onClose={() => setEditDialog({ open: false, category: null })}
          onSave={handleSaveCategory}
        />
      </CardContent>
    </Card>
  );
};

export default CategoriesManagement;
