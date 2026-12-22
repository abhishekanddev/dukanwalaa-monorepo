import React, { useEffect, useState } from 'react';
import ordersService from '../../services/orders.service';
import { ToastContainer, toast } from 'react-toastify';
import 'react-toastify/dist/ReactToastify.css';
import OrderList from '../../components/orders/OrderList';
import {
    Box,
    Paper,
    Typography,
    Chip,
    Grid
} from '@mui/material';

const NewOrderList = () => {
    const [orders, setOrders] = useState([]);
    const [activeStatus, setActiveStatus] = useState('All');

    const handleOrderStatusUpdate = async (orderId, newStatus) => {
        try {
            await ordersService.updateOrderStatus(orderId, newStatus);
            toast.success('Order status updated successfully!'); // Toast notification
            fetchOrders(activeStatus); // Refresh the orders after updating the status
        } catch (err) {
            console.error('Error updating order status:', err);
        }
    };

    const fetchOrders = async (status) => {
        const fetchedOrders = await ordersService.getAllOrders(); // Fetch all orders
        // Filter orders based on the selected status
        const filteredOrders = status === 'All' ? fetchedOrders : fetchedOrders.filter(order => order.orderStatus === status);
        setOrders(filteredOrders);
    };

    useEffect(() => {
        fetchOrders(activeStatus); // Fetch orders based on the active status
    }, [activeStatus]);

    const handleStatusChange = (status) => {
        setActiveStatus(status);
        fetchOrders(status); // Fetch orders based on the selected status
    };

    return (
        <Box sx={{ width: '100%', mt: 0, mb: 4 }}>
            <Paper elevation={3} sx={{ p: 2, mb: 4 }}>
                <Typography variant="h4" gutterBottom>
                    Orders
                </Typography>
                <Box sx={{ mb: 2 }}>
                    {['All', 'AWAITING_CONFIRMATION', 'IN_PROGRESS', 'OUT_FOR_DELIVERY', 'COMPLETED', 'REJECTED'].map(status => (
                        <Chip
                            key={status}
                            label={status}
                            variant={activeStatus === status ? 'filled' : 'outlined'}
                            onClick={() => handleStatusChange(status)}
                            color={activeStatus === status ? 'primary' : 'default'}
                            sx={{ marginRight: 1, marginBottom: 1 }}
                        />
                    ))}
                </Box>
            </Paper>

            <Grid container spacing={3}>
                <Grid item xs={12}>
                    <OrderList
                        orders={orders}
                        onStatusUpdate={handleOrderStatusUpdate}
                        title="ALL ORDERS"
                    />
                </Grid>
            </Grid>
        </Box>
    );
};

export default NewOrderList;
