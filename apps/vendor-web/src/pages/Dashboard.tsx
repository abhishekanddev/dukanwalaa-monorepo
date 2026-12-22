
import { useQuery } from '@tanstack/react-query';
import { getDashboardData } from '@/lib/api';
import { Card, CardHeader, CardTitle, CardContent } from '@/components/ui/card';
import { useToast } from '@/hooks/use-toast';
import { 
  TrendingUp, 
  ShoppingCart, 
  CircleDollarSign,
  Clock,
  ChartBar,
  ArrowUp,
  LayoutDashboard,
  IndianRupee
} from 'lucide-react';
import {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
  ChartLegend
} from '@/components/ui/chart';
import { 
  BarChart, 
  Bar, 
  LineChart, 
  Line, 
  XAxis, 
  YAxis, 
  CartesianGrid, 
  Tooltip, 
  ResponsiveContainer, 
  PieChart, 
  Pie, 
  Cell
} from 'recharts';

export default function Dashboard() {
  const { toast } = useToast();

  const { data: dashboardData, isLoading } = useQuery({
    queryKey: ['dashboard'],
    queryFn: getDashboardData,
    meta: {
      onSettled: (_, error) => {
        if (error) {
          toast({
            variant: "destructive",
            description: "Failed to fetch dashboard data."
          });
        }
      }
    }
  });

  if (isLoading) {
    return (
      <div className="flex items-center justify-center h-[400px]">
        <div className="flex flex-col items-center gap-2">
          <div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent"></div>
          <p className="text-sm text-muted-foreground">Loading dashboard data...</p>
        </div>
      </div>
    );
  }

  // Safely extract data with default values to prevent undefined errors
  const data = dashboardData?.data || {
    total_sale: 0,
    current_month_sale: 0,
    new_orders_worth: 0,
    total_orders: 0,
    current_month_orders: 0,
    new_order_count: 0,
    average_order_value: 0
  };
  
  // Prepare data for the charts with validation
  const salesData = [
    { name: 'Total Sales', value: data.total_sale || 0 },
    { name: 'Current Month', value: data.current_month_sale || 0 },
    { name: 'New Orders', value: data.new_orders_worth || 0 }
  ];
  
  const pieData = [
    { name: 'New Orders', value: data.new_order_count || 0 },
    { name: 'Other Orders', value: (data.total_orders - data.new_order_count) || 0 }
  ];
  
  const COLORS = ['#0088FE', '#00C49F'];
  
  // Calculate growth percentages with validation
  const avgOrderPercentage = data.total_sale > 0 ? 
    Math.round((data.average_order_value / data.total_sale) * 100) : 0;
  
  // Format currency with Indian Rupee symbol and validation
  const formatCurrency = (amount) => {
    if (amount === undefined || amount === null) return '₹0';
    return `₹${amount.toLocaleString('en-IN')}`;
  };
  
  return (
    <div className="container mx-auto p-4">
      <div className="flex flex-col space-y-6">
        <div className="flex items-center justify-between">
          <h1 className="text-3xl font-bold tracking-tight flex items-center gap-2">
            <LayoutDashboard className="h-6 w-6" />
            Dashboard
          </h1>
          <div className="flex items-center space-x-2 text-sm text-muted-foreground">
            <Clock className="h-4 w-4" />
            <span>Last updated: {new Date().toLocaleDateString()}</span>
          </div>
        </div>
        
        {/* Metrics Overview */}
        <div className="grid gap-6 sm:grid-cols-1 md:grid-cols-2 lg:grid-cols-3">
          <Card className="hover:shadow-lg transition-shadow bg-gradient-to-br from-white to-blue-50">
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">Total Sales</CardTitle>
              <TrendingUp className="h-4 w-4 text-emerald-500" />
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold flex items-center">
                <IndianRupee className="h-4 w-4 mr-1" />
                {data.total_sale?.toLocaleString('en-IN') || '0'}
              </div>
              <div className="flex items-center mt-1 text-xs">
                <div className="flex items-center text-emerald-500">
                  <ArrowUp className="h-3 w-3 mr-1" />
                  <span className="font-medium flex items-center">
                    <IndianRupee className="h-3 w-3 mr-1" />
                    {data.current_month_sale?.toLocaleString('en-IN') || '0'}
                  </span>
                </div>
                <span className="text-muted-foreground ml-1">this month</span>
              </div>
            </CardContent>
          </Card>

          <Card className="hover:shadow-lg transition-shadow bg-gradient-to-br from-white to-indigo-50">
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">Total Orders</CardTitle>
              <ShoppingCart className="h-4 w-4 text-indigo-500" />
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{data.total_orders || 0}</div>
              <div className="flex items-center mt-1 text-xs">
                <div className="flex items-center text-indigo-500">
                  <ArrowUp className="h-3 w-3 mr-1" />
                  <span className="font-medium">{data.current_month_orders || 0}</span>
                </div>
                <span className="text-muted-foreground ml-1">this month</span>
              </div>
            </CardContent>
          </Card>

          <Card className="hover:shadow-lg transition-shadow bg-gradient-to-br from-white to-amber-50">
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">Average Order Value</CardTitle>
              <CircleDollarSign className="h-4 w-4 text-amber-500" />
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold flex items-center">
                <IndianRupee className="h-4 w-4 mr-1" />
                {data.average_order_value?.toLocaleString('en-IN') || '0'}
              </div>
              <div className="flex items-center mt-1 text-xs">
                <div className="flex items-center text-amber-500">
                  <span className="font-medium">{avgOrderPercentage || 0}% </span>
                </div>
                <span className="text-muted-foreground ml-1">of total sales</span>
              </div>
            </CardContent>
          </Card>
        </div>
        
        {/* Charts - Adjusted layout to prevent overlapping */}
        <div className="grid gap-6 lg:grid-cols-2">
          {/* Sales Chart */}
          <Card className="hover:shadow-lg transition-shadow">
            <CardHeader className="flex flex-row items-center justify-between">
              <CardTitle className="text-base font-medium">Sales Overview</CardTitle>
              <ChartBar className="h-4 w-4 text-muted-foreground" />
            </CardHeader>
            <CardContent className="h-[300px]">
              <ChartContainer
                config={{
                  total: { label: "Total Sales", theme: { light: "#0088FE", dark: "#0088FE" } },
                  month: { label: "Current Month", theme: { light: "#00C49F", dark: "#00C49F" } },
                  new: { label: "New Orders", theme: { light: "#FFBB28", dark: "#FFBB28" } },
                }}
              >
                <BarChart 
                  data={salesData} 
                  margin={{ top: 20, right: 30, left: 20, bottom: 5 }}
                >
                  <CartesianGrid strokeDasharray="3 3" opacity={0.2} />
                  <XAxis dataKey="name" fontSize={12} />
                  <YAxis fontSize={12} tickFormatter={(value) => `₹${value}`} />
                  <ChartTooltip
                    content={(props) => {
                      if (props.active && props.payload && props.payload.length) {
                        return (
                          <div className="bg-white p-2 border rounded shadow">
                            <p className="font-medium">{props.label}</p>
                            <p className="text-emerald-600">
                              <IndianRupee className="h-3 w-3 inline" /> 
                              {props.payload[0].value?.toLocaleString('en-IN') || '0'}
                            </p>
                          </div>
                        );
                      }
                      return null;
                    }}
                  />
                  <Bar dataKey="value" name="value" fill="var(--color-total)" radius={[4, 4, 0, 0]} />
                </BarChart>
              </ChartContainer>
            </CardContent>
          </Card>

          {/* Orders Breakdown */}
          <Card className="hover:shadow-lg transition-shadow">
            <CardHeader className="flex flex-row items-center justify-between">
              <CardTitle className="text-base font-medium">Orders Breakdown</CardTitle>
              <ShoppingCart className="h-4 w-4 text-muted-foreground" />
            </CardHeader>
            <CardContent className="h-[300px] flex flex-col justify-center">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={pieData}
                    cx="50%"
                    cy="50%"
                    innerRadius={60}
                    outerRadius={90}
                    paddingAngle={5}
                    dataKey="value"
                    label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
                  >
                    {pieData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip formatter={(value) => [`${value} orders`, ""]} />
                </PieChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
