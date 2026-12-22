import React, { useState, useEffect, useCallback } from 'react';
import { 
  Box,
  Container,
  Grid,
  useTheme,
  useMediaQuery
} from '@mui/material';
import ordersService from '../services/orders.service';
import authService from '../services/auth.service';
import categoriesService from '../services/categories.service';
import dashboardService from '../services/dashboard.service';
import OrderList from '../components/orders/OrderList';
import CategoriesManagement from '../components/dashboard/CategoriesManagement';
import DashboardItemsManagement from '../components/dashboard/DashboardItemsManagement';
import AddDashboardItemDialog from '../components/dashboard/AddDashboardItemDialog';

const Dashboard = () => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));
  const [newOrders, setNewOrders] = useState([]);
  const [inProgressOrders, setInProgressOrders] = useState([]);
  const [categories, setCategories] = useState([]);
  const [dashboardItems, setDashboardItems] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [openAddDashboardItem, setOpenAddDashboardItem] = useState(false);
  const [selectedDashboardItem, setSelectedDashboardItem] = useState(null);

  // Fetch categories
  const fetchCategories = useCallback(async () => {
    try {
      const categoriesData = await categoriesService.getCategories();
      setCategories(categoriesData || []);
    } catch (err) {
      console.error('Error fetching categories:', err);
    }
  }, []);

  // Fetch dashboard items
  const fetchDashboardItems = useCallback(async () => {
    try {
      const itemsData = await dashboardService.getDashboardItems();
      setDashboardItems(itemsData || []);
    } catch (err) {
      console.error('Error fetching dashboard items:', err);
    }
  }, []);

  const fetchOrders = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      
      const [newOrdersData, inProgressOrdersData] = await Promise.all([
        ordersService.getNewOrders(),
        ordersService.getInProgressOrders()
      ]);

      setNewOrders(newOrdersData || []);
      setInProgressOrders(inProgressOrdersData || []);
    } catch (err) {
      setError('Failed to fetch orders');
      console.error('Error fetching orders:', err);
    } finally {
      setLoading(false);
    }
  }, []);

  // Initial data fetch
  useEffect(() => {
    fetchOrders();
    fetchCategories();
    fetchDashboardItems();

    const interval = setInterval(fetchOrders, 60000);
    return () => clearInterval(interval);
  }, [fetchOrders, fetchCategories, fetchDashboardItems]);

  const handleOrderStatusUpdate = async (orderId, newStatus, options = {}) => {
    try {
      await ordersService.updateOrderStatus(orderId, newStatus, options);
      setNewOrders(prevOrders => 
        prevOrders.filter(order => order.id !== orderId)
      );
      
      setInProgressOrders(prevOrders => {
        if (newStatus === 'IN_PROGRESS') {
          const updatedOrder = newOrders.find(order => order.id === orderId);
          if (updatedOrder) {
            return [...prevOrders, { ...updatedOrder, orderStatus: newStatus }];
          }
        }
        return prevOrders.filter(order => order.id !== orderId);
      });

      await fetchOrders();
    } catch (err) {
      console.error('Error updating order status:', err);
      await fetchOrders();
    }
  };

  const handleAddCategory = async (categoryData) => {
    try {
      const response = await categoriesService.createCategory(categoryData);
      if (response.status) {
        await fetchCategories();
      }
    } catch (err) {
      console.error('Error creating category:', err);
      throw err;
    }
  };

  const handleEditCategory = async (categoryId, categoryData) => {
    try {
      const response = await categoriesService.editCategory(categoryId, categoryData);
      if (response.status) {
        await fetchCategories();
      }
    } catch (err) {
      console.error('Error editing category:', err);
      throw err;
    }
  };

  const handleDeleteCategory = async (category) => {
    try {
      const response = await categoriesService.deleteCategory(category.id);
      if (response.status) {
        await fetchCategories();
      }
    } catch (err) {
      console.error('Error deleting category:', err);
    }
  };

  const handleDashboardItemSuccess = async (dashboardItemData) => {
    await fetchDashboardItems();
    setSelectedDashboardItem(null);
    setOpenAddDashboardItem(false);
  };

  const handleDeleteDashboardItem = async (item) => {
    try {
      const response = await dashboardService.removeDashboardItem(item.id);
      if (response.status) {
        await fetchDashboardItems();
      }
    } catch (err) {
      console.error('Error removing dashboard item:', err);
    }
  };

  return (
    <Container maxWidth="xl" sx={{ px: { xs: 2, sm: 3 } }}>
      <Grid container spacing={3}>
        <Grid item xs={12} lg={12}>
          <OrderList
            orders={newOrders}
            onStatusUpdate={handleOrderStatusUpdate}
            title="New Orders"
          />
          <OrderList
            orders={inProgressOrders}
            onStatusUpdate={handleOrderStatusUpdate}
            title="In-Progress Orders"
          />
        </Grid>
      </Grid>

      <Box sx={{ mt: 4 }}>
        <CategoriesManagement
          categories={categories}
          onAddCategory={handleAddCategory}
          onEditCategory={handleEditCategory}
          onDeleteCategory={handleDeleteCategory}
        />
      </Box>

      <Box sx={{ mt: 4 }}>
        <DashboardItemsManagement
          items={dashboardItems}
          onAddItem={() => {
            setSelectedDashboardItem(null);
            setOpenAddDashboardItem(true);
          }}
          onEditItem={(item) => {
            setSelectedDashboardItem(item);
            setOpenAddDashboardItem(true);
          }}
          onDeleteItem={handleDeleteDashboardItem}
          onViewProduct={(product) => {/* Handle product view */}}
        />
      </Box>

      <AddDashboardItemDialog
        open={openAddDashboardItem}
        item={selectedDashboardItem}
        onClose={() => {
          setOpenAddDashboardItem(false);
          setSelectedDashboardItem(null);
        }}
        onSuccess={handleDashboardItemSuccess}
      />
    </Container>
  );
};

export default Dashboard;
