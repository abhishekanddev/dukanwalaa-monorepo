import React, { useState, useEffect, useMemo } from 'react';
import { Line } from 'react-chartjs-2';
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  PointElement,
  LineElement,
  Title,
  Tooltip,
  Legend,
  Filler
} from 'chart.js';
import { Card, CardContent, Typography, Box, useTheme, LinearProgress } from '@mui/material';
import ordersService from '../services/orders.service';

// Register ChartJS components
ChartJS.register(
  CategoryScale,
  LinearScale,
  PointElement,
  LineElement,
  Title,
  Tooltip,
  Legend,
  Filler
);

const OrderTrendChart = () => {
  const theme = useTheme();
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [orderData, setOrderData] = useState({
    newOrders: [],
    completedOrders: []
  });

  useEffect(() => {
    let mounted = true;

    const fetchOrderData = async () => {
      try {
        setLoading(true);
        setError(null);

        // Both service methods already have AbortController handling
        const [newOrdersData, completedOrdersData] = await Promise.all([
          ordersService.getNewOrders(),
          ordersService.getCompletedOrders()
        ]);

        // Only update state if component is still mounted
        if (mounted) {
          // Group orders by day
          const groupedNewOrders = groupOrdersByDay(newOrdersData);
          const groupedCompletedOrders = groupOrdersByDay(completedOrdersData);

          setOrderData({
            newOrders: groupedNewOrders,
            completedOrders: groupedCompletedOrders
          });
        }
      } catch (err) {
        // Only update error state if component is still mounted
        if (mounted) {
          // Don't show error for cancelled requests
          if (err.name !== 'AbortError') {
            setError('Failed to fetch order data');
            console.error('Error fetching order data:', err);
          }
        }
      } finally {
        // Only update loading state if component is still mounted
        if (mounted) {
          setLoading(false);
        }
      }
    };

    fetchOrderData();

    // Cleanup function to handle unmounting
    return () => {
      mounted = false;
      // The service's AbortController will automatically cancel pending requests
      // when new ones are made with the same request ID
    };
  }, []);

  const groupOrdersByDay = (orders) => {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const groupedOrders = new Array(7).fill(0);

    orders.forEach(order => {
      const date = new Date(order.createdAt * 1000);
      const dayIndex = date.getDay();
      groupedOrders[dayIndex]++;
    });

    // Rotate array to start from current day
    const today = new Date().getDay();
    const rotatedOrders = [
      ...groupedOrders.slice(today),
      ...groupedOrders.slice(0, today)
    ];

    return rotatedOrders;
  };

  const chartData = useMemo(() => ({
    labels: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].slice(-7),
    datasets: [
      {
        label: 'New Orders',
        data: orderData.newOrders,
        borderColor: theme.palette.warning.main,
        backgroundColor: theme.palette.warning.light,
        fill: true,
        tension: 0.4,
      },
      {
        label: 'Completed Orders',
        data: orderData.completedOrders,
        borderColor: theme.palette.success.main,
        backgroundColor: theme.palette.success.light,
        fill: true,
        tension: 0.4,
      }
    ]
  }), [orderData, theme.palette]);

  const options = useMemo(() => ({
    responsive: true,
    plugins: {
      legend: {
        position: 'top',
      },
      title: {
        display: false
      },
      tooltip: {
        mode: 'index',
        intersect: false,
      }
    },
    scales: {
      y: {
        beginAtZero: true,
        grid: {
          color: theme.palette.divider,
        },
        ticks: {
          stepSize: 1
        }
      },
      x: {
        grid: {
          color: theme.palette.divider,
        },
      }
    },
    interaction: {
      mode: 'nearest',
      axis: 'x',
      intersect: false
    }
  }), [theme.palette.divider]);

  if (error) {
    return (
      <Card>
        <CardContent>
          <Typography color="error" align="center">
            {error}
          </Typography>
        </CardContent>
      </Card>
    );
  }

  return (
    <Card>
      <CardContent>
        <Typography variant="h6" gutterBottom>
          Order Trends
        </Typography>
        <Typography variant="body2" color="text.secondary" gutterBottom>
          Last 7 days order activity
        </Typography>
        {loading ? (
          <Box sx={{ py: 4 }}>
            <LinearProgress />
          </Box>
        ) : (
          <Box sx={{ height: 300, mt: 2 }}>
            <Line data={chartData} options={options} />
          </Box>
        )}
      </CardContent>
    </Card>
  );
};

export default OrderTrendChart;
