import React, { useState, useRef } from 'react';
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
  IconButton,
  Typography
} from '@mui/material';
import ImageWithFallback from '../common/ImageWithFallback';
import { PhotoCamera, Close as CloseIcon } from '@mui/icons-material';
import categoriesService from '../../services/categories.service';
import uploadService from '../../services/upload.service';
import authService from '../../services/auth.service';

const AddCategoryDialog = ({ open, onClose, onSuccess }) => {
  const [category, setCategory] = useState({ name: '', imageUrl: '' });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [selectedImage, setSelectedImage] = useState(null);
  const [uploadProgress, setUploadProgress] = useState(false);
  const fileInputRef = useRef(null);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setCategory(prev => ({ ...prev, [name]: value }));
  };

  const handleImageSelect = (e) => {
    const file = e.target.files[0];
    if (file) {
      if (file.type.startsWith('image/')) {
        setSelectedImage(file);
        // Create a preview URL
        const previewUrl = URL.createObjectURL(file);
        setCategory(prev => ({ ...prev, imageUrl: previewUrl }));
      } else {
        setError('Please select an image file');
      }
    }
  };

  const handleImageUpload = async () => {
    if (!selectedImage) return null;
    
    try {
      setUploadProgress(true);
      const response = await uploadService.uploadFile(selectedImage);
      if (response.status) {
        return response.data.fileUrl;
      }
      return null;
    } catch (err) {
      setError('Failed to upload image. Please try again.');
      console.error('Error uploading image:', err);
      return null;
    } finally {
      setUploadProgress(false);
    }
  };

  const handleSubmit = async () => {
    try {
      setLoading(true);
      setError('');
      
      // Upload image if selected but not yet uploaded
      let imageUrl = category.imageUrl;
      if (selectedImage && category.imageUrl.startsWith('blob:')) {
        const uploadedUrl = await handleImageUpload();
        if (!uploadedUrl) {
          setError('Failed to upload image. Please try again.');
          return;
        }
        imageUrl = uploadedUrl;
      }
      
      const response = await categoriesService.createCategory({
        vendorId: authService.getVendorId(),
        name: category.name,
        imageUrl
      });

      if (response.status) {
        // Cleanup blob URL
        if (category.imageUrl.startsWith('blob:')) {
          URL.revokeObjectURL(category.imageUrl);
        }
        setCategory({ name: '', imageUrl: '' });
        setSelectedImage(null);
        onSuccess(response.data);
        onClose();
      }
    } catch (err) {
      setError(err.message || 'Failed to create category');
    } finally {
      setLoading(false);
    }
  };

  const handleClearImage = () => {
    if (category.imageUrl.startsWith('blob:')) {
      URL.revokeObjectURL(category.imageUrl);
    }
    setSelectedImage(null);
    setCategory(prev => ({ ...prev, imageUrl: '' }));
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
  };

  return (
    <Dialog 
      open={open} 
      onClose={() => !loading && onClose()}
      maxWidth="sm"
      fullWidth
      PaperProps={{
        sx: {
          borderRadius: 2,
        }
      }}
    >
      <DialogTitle sx={{ pb: 2, borderBottom: 1, borderColor: 'divider' }}>
        Add New Category
      </DialogTitle>
      <DialogContent sx={{ py: 3 }}>
        {error && (
          <Alert severity="error" sx={{ mb: 2 }}>
            {error}
          </Alert>
        )}
        <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
          <TextField
            autoFocus
            label="Category Name"
            name="name"
            value={category.name}
            onChange={handleChange}
            fullWidth
            required
            disabled={loading}
          />
          
          <Box sx={{ 
            border: '1px dashed',
            borderColor: 'divider',
            borderRadius: 1,
            p: 2,
            textAlign: 'center',
            position: 'relative',
            minHeight: 150,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center'
          }}>
            {category.imageUrl ? (
              <Box sx={{ position: 'relative', width: '100%' }}>
                <ImageWithFallback
                  src={category.imageUrl}
                  alt="Category preview"
                  width="100%"
                  height={200}
                  objectFit="contain"
                />
                <IconButton
                  size="small"
                  onClick={handleClearImage}
                  sx={{
                    position: 'absolute',
                    top: 8,
                    right: 8,
                    bgcolor: 'background.paper',
                    boxShadow: 1,
                    '&:hover': { bgcolor: 'action.hover' }
                  }}
                >
                  <CloseIcon />
                </IconButton>
              </Box>
            ) : (
              <Box>
                <input
                  type="file"
                  accept="image/*"
                  onChange={handleImageSelect}
                  style={{ display: 'none' }}
                  ref={fileInputRef}
                />
                <Button
                  variant="outlined"
                  component="span"
                  onClick={() => fileInputRef.current?.click()}
                  startIcon={<PhotoCamera />}
                  disabled={loading}
                >
                  Upload Image
                </Button>
                <Typography variant="caption" display="block" sx={{ mt: 1, color: 'text.secondary' }}>
                  Click to upload category image
                </Typography>
              </Box>
            )}
            {uploadProgress && (
              <Box sx={{ 
                position: 'absolute',
                top: 0,
                left: 0,
                right: 0,
                bottom: 0,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                bgcolor: 'rgba(255, 255, 255, 0.8)'
              }}>
                <CircularProgress size={24} />
              </Box>
            )}
          </Box>
        </Box>
      </DialogContent>
      <DialogActions sx={{ px: 3, py: 2, borderTop: 1, borderColor: 'divider' }}>
        <Button 
          onClick={onClose} 
          disabled={loading}
          variant="outlined"
        >
          Cancel
        </Button>
        <Button
          onClick={handleSubmit}
          variant="contained"
          disabled={loading || !category.name || !category.imageUrl}
          startIcon={loading && <CircularProgress size={20} />}
        >
          {loading ? 'Creating...' : 'Create Category'}
        </Button>
      </DialogActions>
    </Dialog>
  );
};

AddCategoryDialog.propTypes = {
  open: PropTypes.bool.isRequired,
  onClose: PropTypes.func.isRequired,
  onSuccess: PropTypes.func.isRequired
};

export default AddCategoryDialog;
