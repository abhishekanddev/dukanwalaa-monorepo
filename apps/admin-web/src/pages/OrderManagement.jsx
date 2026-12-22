import React, { useState, useEffect } from 'react';
import {
  Button,
  Typography,
  Box,
  Chip,
  IconButton,
  CircularProgress
} from '@mui/material';
import {
  Refresh as RefreshIcon,
  ShoppingBag as OrderIcon
} from '@mui/icons-material';
import ordersService from '../services/orders.service';
import { ORDER_STATUS } from '../models/Order';
import OrderList from '../components/orders/OrderList';

const EmptyState = ({ message, loading }) => (
  <Box 
    sx={{ 
      p: 4, 
      display: 'flex', 
      flexDirection: 'column', 
      alignItems: 'center',
      gap: 2
    }}
  >
    {loading ? (
      <CircularProgress />
    ) : (
      <OrderIcon sx={{ fontSize: 48, color: 'text.secondary' }} />
    )}
    <Typography color="text.secondary" variant="h6">
      {message}
    </Typography>
  </Box>
);

const OrderManagement = () => {
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [activeStatus, setActiveStatus] = useState(ORDER_STATUS.NEW);
  const [refreshing, setRefreshing] = useState(false);

  const fetchOrdersByStatus = async (status) => {
    try {
      setLoading(true);
      setError(null);
      let response;

      // Clear cache before fetching to ensure fresh data
      ordersService.clearCache();

      response = await ordersService.getOrdersByStatus(status);

      if (!response) {
        throw new Error('No response received from server');
      }

      setOrders(response);
      
      // Log the fetched orders for debugging
      console.log(`Fetched ${response.length} orders for status ${status}`);
      response.forEach(order => {
        console.log(`Order ${order.id}: ${order.orderStatus}`);
      });
      
    } catch (err) {
      setError('Failed to fetch orders: ' + err.message);
      console.error('Error fetching orders:', err);
      // Set empty array to prevent undefined errors
      setOrders([]);
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  };

  useEffect(() => {
    fetchOrdersByStatus(activeStatus); // Call with the active status
  }, [activeStatus]);

  const handleStatusChange = (status) => {
    setActiveStatus(status);
    fetchOrdersByStatus(status);
  };

  const renderContent = () => {
    if (loading) {
      return <EmptyState message="Loading orders..." loading={true} />;
    }

    if (error) {
      return <EmptyState message={error} />;
    }

    if (!orders.length) {
      const messages = {
        0: 'No new orders available',
        1: 'No orders in progress',
        2: 'No orders out for delivery',
        3: 'No completed orders'
      };
      return <EmptyState message={messages[activeStatus]} />;
    }

    const title = `Orders - ${activeStatus}`;

    return (
      <OrderList 
        orders={orders}
        title={title}
      />
    );
  };

  return (
    <div className="p-4">
      <Typography variant="h4" component="h1" gutterBottom>
        Order Management
      </Typography>

      <Box sx={{ mb: 3, display: 'flex', gap: 2, alignItems: 'center' }}>
        {Object.values(ORDER_STATUS).map(status => (
          <Chip
            key={status}
            label={status}
            variant={activeStatus === status ? 'filled' : 'outlined'}
            onClick={() => handleStatusChange(status)}
            color={activeStatus === status ? 'primary' : 'default'}
          />
        ))}
      </Box>

      <Box sx={{ mb: 3, display: 'flex', gap: 2, alignItems: 'center' }}>
        <IconButton 
          onClick={() => {
            setRefreshing(true);
            fetchOrdersByStatus(activeStatus); // Refresh with the active status
          }} 
          disabled={refreshing}
        >
          <RefreshIcon className={refreshing ? 'animate-spin' : ''} />
        </IconButton>
      </Box>

      {renderContent()}
    </div>
  );
};

export default OrderManagement;