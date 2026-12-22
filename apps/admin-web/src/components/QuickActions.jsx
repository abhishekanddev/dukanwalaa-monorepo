import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Card,
  CardContent,
  Typography,
  Box,
  IconButton,
  Tooltip,
  useTheme,
  alpha,
  CircularProgress,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Button
} from '@mui/material';
import {
  AddCircle as AddIcon,
  LocalShipping as ShippingIcon,
  Inventory as InventoryIcon,
  Settings as SettingsIcon,
  TrendingUp as TrendingUpIcon
} from '@mui/icons-material';
import { motion } from 'framer-motion';

const MotionIconButton = motion(IconButton);

const QuickActions = () => {
  const theme = useTheme();
  const navigate = useNavigate();
  const [loading, setLoading] = useState('');
  const [confirmDialog, setConfirmDialog] = useState({ open: false, action: null });
  
  const actions = [
    {
      title: 'Add Product',
      icon: AddIcon,
      color: 'primary',
      tooltip: 'Add new product to inventory',
      path: '/products/add',
      requiresConfirmation: false,
      requiresBackend: false
    },
    {
      title: 'Delivery Radius',
      icon: ShippingIcon,
      color: 'success',
      tooltip: 'Set delivery radius',
      path: '/settings/delivery',
      requiresConfirmation: true,
      requiresBackend: true
    },
    {
      title: 'Minimum Order',
      icon: InventoryIcon,
      color: 'warning',
      tooltip: 'Set minimum order amount',
      path: '/settings/minimum-order',
      requiresConfirmation: true,
      requiresBackend: true
    },
    {
      title: 'Store Analytics',
      icon: TrendingUpIcon,
      color: 'info',
      tooltip: 'View store analytics',
      path: '/analytics',
      requiresConfirmation: false,
      requiresBackend: true
    },
    {
      title: 'Settings',
      icon: SettingsIcon,
      color: 'secondary',
      tooltip: 'Store settings',
      path: '/settings',
      requiresConfirmation: true,
      requiresBackend: true
    }
  ];

  const handleActionClick = (action) => {
    setLoading(action.title);
    
    if (action.requiresConfirmation) {
      setConfirmDialog({ open: true, action });
      setLoading('');
    } else {
      executeAction(action);
    }
  };

  const executeAction = async (action) => {
    let timeoutId;
    try {
      // For actions that require backend interaction
      if (action.requiresBackend) {
        await new Promise((resolve, reject) => {
          timeoutId = setTimeout(resolve, 500); // Simulate API call
        });
      }
      navigate(action.path);
    } catch (error) {
      console.error(`Error executing action ${action.title}:`, error);
    } finally {
      if (timeoutId) {
        clearTimeout(timeoutId);
      }
      setLoading('');
      setConfirmDialog({ open: false, action: null });
    }
  };

  const handleConfirmDialogClose = () => {
    setConfirmDialog({ open: false, action: null });
    setLoading('');
  };

  const handleConfirmAction = () => {
    if (confirmDialog.action) {
      executeAction(confirmDialog.action);
    }
  };

  return (
    <>
      <Card 
        sx={{ 
          background: `linear-gradient(145deg, ${theme.palette.background.paper} 0%, ${alpha(theme.palette.primary.light, 0.1)} 100%)`,
          boxShadow: theme.shadows[2]
        }}
      >
        <CardContent>
          <Typography variant="h6" gutterBottom sx={{ fontWeight: 'bold' }}>
            Quick Actions
          </Typography>
          <Box 
            sx={{ 
              display: 'flex', 
              justifyContent: 'space-around', 
              flexWrap: 'wrap',
              gap: 2,
              mt: 2 
            }}
          >
            {actions.map((action, index) => (
              <Tooltip key={action.title} title={action.tooltip}>
                <Box 
                  sx={{ 
                    textAlign: 'center',
                    minWidth: 100
                  }}
                >
                  <MotionIconButton
                    onClick={() => handleActionClick(action)}
                    disabled={!!loading}
                    initial={{ scale: 0 }}
                    animate={{ scale: 1 }}
                    transition={{ delay: index * 0.1 }}
                    whileHover={{ 
                      scale: 1.1,
                      boxShadow: theme.shadows[8]
                    }}
                    whileTap={{ scale: 0.95 }}
                    sx={{
                      bgcolor: alpha(theme.palette[action.color].main, 0.1),
                      color: theme.palette[action.color].main,
                      p: 2,
                      '&:hover': {
                        bgcolor: alpha(theme.palette[action.color].main, 0.2),
                      },
                      transition: 'all 0.3s',
                      position: 'relative'
                    }}
                  >
                    {loading === action.title ? (
                      <CircularProgress
                        size={24}
                        sx={{
                          color: theme.palette[action.color].main,
                          position: 'absolute'
                        }}
                      />
                    ) : (
                      <action.icon />
                    )}
                  </MotionIconButton>
                  <Typography 
                    variant="caption" 
                    display="block" 
                    sx={{ 
                      mt: 1,
                      fontWeight: 'medium',
                      color: theme.palette.text.secondary
                    }}
                  >
                    {action.title}
                  </Typography>
                </Box>
              </Tooltip>
            ))}
          </Box>
        </CardContent>
      </Card>

      <Dialog
        open={confirmDialog.open}
        onClose={handleConfirmDialogClose}
        aria-labelledby="confirm-dialog-title"
      >
        <DialogTitle id="confirm-dialog-title">
          Confirm Action
        </DialogTitle>
        <DialogContent>
          <Typography>
            Are you sure you want to proceed with {confirmDialog.action?.title}?
          </Typography>
        </DialogContent>
        <DialogActions>
          <Button onClick={handleConfirmDialogClose} color="inherit">
            Cancel
          </Button>
          <Button 
            onClick={handleConfirmAction} 
            color="primary" 
            variant="contained"
            disabled={!!loading}
          >
            {loading ? 'Processing...' : 'Proceed'}
          </Button>
        </DialogActions>
      </Dialog>
    </>
  );
};

export default QuickActions;
