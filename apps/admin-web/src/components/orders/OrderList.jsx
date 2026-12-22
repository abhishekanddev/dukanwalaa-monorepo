import { toast } from 'react-toastify';
import React, { useState } from 'react';
import {
  Box,
  Card,
  CardContent,
  Typography,
  Collapse,
  IconButton,
  Grid,
  Chip,
  Button,
  Stack,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogContentText,
  DialogActions,
  TextField,
  useTheme,
  useMediaQuery
} from '@mui/material';
import ImageWithFallback from '../common/ImageWithFallback';
import {
  ExpandMore as ExpandMoreIcon,
  LocalShipping,
  Cancel,
  CheckCircle,
  AccessTime
} from '@mui/icons-material';
import { styled } from '@mui/material/styles';
import { Order, ORDER_STATUS } from '../../models/Order';

const ExpandMore = styled((props) => {
  const { expand, ...other } = props;
  return <IconButton {...other} />;
})(({ theme, expand }) => ({
  transform: !expand ? 'rotate(0deg)' : 'rotate(180deg)',
  marginLeft: 'auto',
  transition: theme.transitions.create('transform', {
    duration: theme.transitions.duration.shortest,
  }),
}));

const OrderList = ({ orders = [], onStatusUpdate, title }) => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));
  const [expandedId, setExpandedId] = useState(null);
  const [loading, setLoading] = useState({});

  const handleExpandClick = (orderId) => {
    setExpandedId(expandedId === orderId ? null : orderId);
  };

  const getStatusColor = (status) => {
    switch (status) {
      case ORDER_STATUS.NEW:
        return 'warning';
      case ORDER_STATUS.IN_PROGRESS:
        return 'info';
      case ORDER_STATUS.OUT_FOR_DELIVERY:
        return 'info';
      case ORDER_STATUS.COMPLETED:
        return 'success';
      case ORDER_STATUS.CANCELLED:
        return 'error';
      case ORDER_STATUS.REJECTED:
        return 'error';
      default:
        return 'default';
    }
  };

  const [rejectionReason, setRejectionReason] = useState('');
  const [showRejectionDialog, setShowRejectionDialog] = useState(false);
  const [selectedOrderId, setSelectedOrderId] = useState(null);

  const handleReject = (orderId) => {
    setSelectedOrderId(orderId);
    setShowRejectionDialog(true);
  };

  const handleRejectionSubmit = async () => {
    if (!rejectionReason.trim()) {
      return;
    }
    try {
      setLoading(prev => ({ ...prev, [selectedOrderId]: true }));
      await onStatusUpdate(selectedOrderId, ORDER_STATUS.REJECTED, { rejectionReason });
      toast.success('Order rejected successfully');
      setShowRejectionDialog(false);
      setRejectionReason('');
      setSelectedOrderId(null);
    } catch (error) {
      console.error('Error rejecting order:', error);
      toast.error('Failed to reject order');
    } finally {
      setLoading(prev => ({ ...prev, [selectedOrderId]: false }));
    }
  };

  const getActionButtons = (order) => {
    if (order.isTerminalState()) {
      return [];
    }

    const actions = [];

    const handleStatusUpdate = async (newStatus, options = {}) => {
      try {
        setLoading(prev => ({ ...prev, [order.id]: true }));
        await onStatusUpdate(order.id, newStatus, options);
        toast.success('Order status updated successfully');
      } catch (error) {
        console.error('Error updating order status:', error);
        toast.error('Failed to update order status');
      } finally {
        setLoading(prev => ({ ...prev, [order.id]: false }));
      }
    };
    
    if (order.canAccept()) {
      actions.push(
        <Button
          key="accept"
          variant="contained"
          color="primary"
          size="small"
          onClick={() => handleStatusUpdate(ORDER_STATUS.IN_PROGRESS)}
          startIcon={<LocalShipping />}
          disabled={loading[order.id]}
        >
          Accept
        </Button>
      );
    }

    if (order.canReject()) {
      actions.push(
        <Button
          key="reject"
          variant="contained"
          color="error"
          size="small"
          onClick={() => handleReject(order.id)}
          startIcon={<Cancel />}
          disabled={loading[order.id]}
        >
          Reject
        </Button>
      );
    }

    if (order.canMarkOutForDelivery()) {
      actions.push(
        <Button
          key="outForDelivery"
          variant="contained"
          color="info"
          size="small"
          onClick={() => handleStatusUpdate(ORDER_STATUS.OUT_FOR_DELIVERY)}
          startIcon={<LocalShipping />}
          disabled={loading[order.id]}
        >
          Out for Delivery
        </Button>
      );
    }

    if (order.canComplete()) {
      actions.push(
        <Button
          key="complete"
          variant="contained"
          color="success"
          size="small"
          onClick={() => handleStatusUpdate(ORDER_STATUS.COMPLETED)}
          startIcon={<CheckCircle />}
          disabled={loading[order.id]}
        >
          Complete
        </Button>
      );
    }

    if (order.canCancel()) {
      actions.push(
        <Button
          key="cancel"
          variant="contained"
          color="error"
          size="small"
          onClick={() => handleStatusUpdate(ORDER_STATUS.CANCELLED)}
          startIcon={<Cancel />}
          disabled={loading[order.id]}
        >
          Cancel
        </Button>
      );
    }

    return actions;
  };

  return (
    <Box sx={{ mb: 4 }}>
      <Dialog open={showRejectionDialog} onClose={() => setShowRejectionDialog(false)}>
        <DialogTitle>Reject Order</DialogTitle>
        <DialogContent>
          <DialogContentText>
            Please provide a reason for rejecting this order:
          </DialogContentText>
          <TextField
            autoFocus
            margin="dense"
            label="Rejection Reason"
            type="text"
            fullWidth
            multiline
            rows={3}
            value={rejectionReason}
            onChange={(e) => setRejectionReason(e.target.value)}
          />
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setShowRejectionDialog(false)}>Cancel</Button>
          <Button 
            onClick={handleRejectionSubmit} 
            color="error" 
            variant="contained"
            disabled={loading[selectedOrderId]}
          >
            Reject Order
          </Button>
        </DialogActions>
      </Dialog>
      <Typography 
        variant="h6" 
        gutterBottom 
        sx={{ 
          px: 2,
          py: 1.5,
          bgcolor: 'primary.main',
          color: 'primary.contrastText',
          borderRadius: 1,
          boxShadow: 1,
          fontWeight: 'medium',
          display: 'flex',
          alignItems: 'center',
          gap: 1,
          mb: 2
        }}
      >
        {title}
        <Chip
          label={orders.length}
          size="small"
          sx={{ 
            bgcolor: 'primary.light',
            color: 'primary.contrastText',
            fontWeight: 'bold',
            '.MuiChip-label': { px: 1 }
          }}
        />
      </Typography>
      <Stack spacing={2}>
        {orders.map((orderData) => {
          const order = new Order(orderData);
          const isExpanded = expandedId === order.id;

          return (
            <Card 
              key={order.id} 
              sx={{ 
                width: '100%',
                cursor: 'pointer',
                '&:hover': {
                  bgcolor: 'action.hover'
                },
                transition: theme.transitions.create('background-color', {
                  duration: theme.transitions.duration.shortest
                })
              }}
              onClick={() => handleExpandClick(order.id)}
            >
              <CardContent sx={{ pb: 1 }}>
                <Grid container spacing={2}>
                  {/* Order Header */}
                  <Grid item xs={12}>
                    <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 1 }}>
                      <Typography variant="subtitle1" component="div">
                        Order #{order.id}
                      </Typography>
                      <Box 
                        sx={{ display: 'flex', gap: 1 }}
                        onClick={(e) => e.stopPropagation()} // Prevent card expansion when clicking chips
                      >
                        <Chip
                          label={Order.formatCurrency(order.totalAmount)}
                          color="primary"
                          variant="outlined"
                          size="small"
                          sx={{ '&:hover': { bgcolor: 'action.hover' } }}
                        />
                        <Chip
                          label={`${order.getTotalItems()} items`}
                          color="default"
                          variant="outlined"
                          size="small"
                          sx={{ '&:hover': { bgcolor: 'action.hover' } }}
                        />
                        <Chip
                          label={order.getStatusText()}
                          color={getStatusColor(order.orderStatus)}
                          variant="outlined"
                          size="small"
                          sx={{ '&:hover': { bgcolor: 'action.hover' } }}
                        />
                      </Box>
                    </Box>
                  </Grid>

                  {/* Customer Details */}
                  <Grid item xs={12} sm={6}>
                    <Box sx={{ mb: 1 }}>
                      <Typography 
                        variant="subtitle2" 
                        sx={{ 
                          color: 'primary.main',
                          fontWeight: 'medium',
                          mb: 1
                        }}
                      >
                        Customer Details
                      </Typography>
                      <Typography variant="body2" sx={{ fontWeight: 'medium' }}>
                        {order.name} - {order.mobile}
                      </Typography>
                      <Typography variant="body2" sx={{ color: 'text.secondary', mt: 0.5 }}>
                        {order.address}
                      </Typography>
                    </Box>
                  </Grid>

                  {/* Order Time and Actions */}
                  <Grid item xs={12} sm={6}>
                    <Box sx={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
                      <Typography 
                        variant="subtitle2" 
                        sx={{ 
                          color: 'primary.main',
                          fontWeight: 'medium',
                          mb: 1,
                          display: 'flex',
                          alignItems: 'center',
                          gap: 0.5
                        }}
                      >
                        <AccessTime sx={{ fontSize: 18 }} />
                        Order Time
                      </Typography>
                      <Typography variant="body2" sx={{ fontWeight: 'medium' }}>
                        {order.getFormattedDate()}
                      </Typography>
                      <Box 
                        sx={{ display: 'flex', gap: 1, flexWrap: 'wrap', mt: 'auto' }}
                        onClick={(e) => e.stopPropagation()} // Prevent card expansion when clicking buttons
                      >
                        {getActionButtons(order)}
                      </Box>
                    </Box>
                  </Grid>

                  {/* Products List (Collapsible) */}
                  <Grid item xs={12}>
                    <Collapse in={isExpanded} timeout="auto" unmountOnExit>
                      <Box sx={{ mt: 1, bgcolor: 'grey.50', borderRadius: 1, p: 2, mx: -2, boxShadow: 'inset 0 2px 4px 0 rgba(0,0,0,0.05)' }}>
                        <Typography variant="subtitle2" gutterBottom sx={{ px: 2 }}>
                          Products:
                        </Typography>
                        <Grid container spacing={2} sx={{ px: 1, mt: 0.5 }}>
                          {order.products.map((product) => (
                            <Grid item xs={12} sm={6} md={4} key={product.id}>
                              <Card 
                                sx={{ 
                                  display: 'flex', 
                                  height: '100%',
                                  '&:hover': {
                                    boxShadow: 2,
                                    bgcolor: 'action.hover'
                                  },
                                  transition: theme.transitions.create(['box-shadow', 'background-color'], {
                                    duration: theme.transitions.duration.shortest
                                  })
                                }}
                              >
                                <Box sx={{ 
                                  width: 80,
                                  height: 80,
                                  flexShrink: 0,
                                  display: 'flex',
                                  alignItems: 'center',
                                  justifyContent: 'center',
                                  bgcolor: 'background.default',
                                  borderRight: 1,
                                  borderColor: 'divider'
                                }}>
                                  <ImageWithFallback
                                    src={product.image}
                                    alt={product.name}
                                    width="100%"
                                    height="100%"
                                    objectFit="cover"
                                  />
                                </Box>
                                <CardContent sx={{ 
                                  flex: 1, 
                                  py: 1, 
                                  px: 1.5,
                                  '&:last-child': { pb: 1 } 
                                }}>
                                  <Box sx={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
                                    <Typography 
                                      variant="body2" 
                                      sx={{ 
                                        display: '-webkit-box',
                                        WebkitLineClamp: 2,
                                        WebkitBoxOrient: 'vertical',
                                        overflow: 'hidden',
                                        lineHeight: 1.2,
                                        minHeight: '2.4em',
                                        mb: 'auto'
                                      }}
                                      title={product.name}
                                    >
                                      {product.name}
                                    </Typography>
                                    <Box sx={{ 
                                      mt: 0.5,
                                      display: 'flex',
                                      justifyContent: 'space-between',
                                      alignItems: 'center'
                                    }}>
                                      <Typography variant="body2" color="text.secondary">
                                        {Order.formatCurrency(product.price)} X {product.quantity}pc
                                      </Typography>
                                    </Box>
                                  </Box>
                                </CardContent>
                              </Card>
                            </Grid>
                          ))}
                        </Grid>
                      </Box>
                    </Collapse>
                  </Grid>
                </Grid>
              </CardContent>
              <Box sx={{ 
                display: 'flex', 
                alignItems: 'center', 
                pl: 2, 
                pb: 1,
                borderTop: '1px solid',
                borderColor: 'divider',
                mt: 1
              }}>
                <Typography variant="body2" color="text.secondary">
                  {isExpanded ? 'Hide' : 'View'} Products ({order.products.length})
                </Typography>
                <ExpandMore
                  expand={isExpanded}
                  aria-expanded={isExpanded}
                  aria-label="show products"
                  onClick={(e) => {
                    e.stopPropagation(); // Prevent double-toggle when clicking the icon
                    handleExpandClick(order.id);
                  }}
                >
                  <ExpandMoreIcon />
                </ExpandMore>
              </Box>
            </Card>
          );
        })}
      </Stack>
    </Box>
  );
};

export default OrderList;
