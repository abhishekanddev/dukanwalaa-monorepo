
import React, { useState } from 'react';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { ArrowLeft, Search, Package, FolderOpen, Clock, CheckCircle, XCircle } from 'lucide-react';
import { useNavigate } from 'react-router-dom';

interface NotificationHistoryItem {
  id: string;
  title: string;
  type: 'search' | 'product' | 'category';
  datetime: string;
  status: 'success' | 'failed';
  customerId: string;
}

export default function NotificationHistory() {
  const navigate = useNavigate();
  
  // Mock data - replace with actual API call
  const [notifications] = useState<NotificationHistoryItem[]>([
    {
      id: '1',
      title: 'New Products Available',
      type: 'search',
      datetime: '2025-01-24 10:30 AM',
      status: 'success',
      customerId: 'CUST001'
    },
    {
      id: '2',
      title: 'Check out this amazing product!',
      type: 'product',
      datetime: '2025-01-24 09:15 AM',
      status: 'success',
      customerId: 'CUST002'
    },
    {
      id: '3',
      title: 'Explore our electronics category',
      type: 'category',
      datetime: '2025-01-24 08:45 AM',
      status: 'failed',
      customerId: 'CUST003'
    },
    {
      id: '4',
      title: 'Special offers just for you',
      type: 'search',
      datetime: '2025-01-23 06:20 PM',
      status: 'success',
      customerId: 'CUST004'
    },
    {
      id: '5',
      title: 'Limited time deal on smartphones',
      type: 'product',
      datetime: '2025-01-23 03:10 PM',
      status: 'success',
      customerId: 'CUST005'
    }
  ]);

  const getTypeIcon = (type: string) => {
    switch (type) {
      case 'search': return <Search className="h-4 w-4" />;
      case 'product': return <Package className="h-4 w-4" />;
      case 'category': return <FolderOpen className="h-4 w-4" />;
      default: return <Clock className="h-4 w-4" />;
    }
  };

  const getTypeColor = (type: string) => {
    switch (type) {
      case 'search': return 'bg-blue-100 text-blue-700';
      case 'product': return 'bg-green-100 text-green-700';
      case 'category': return 'bg-purple-100 text-purple-700';
      default: return 'bg-gray-100 text-gray-700';
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-pink-50 to-indigo-50">
      {/* Top Navbar */}
      <div className="bg-white/80 backdrop-blur-sm border-b border-purple-200 sticky top-0 z-50">
        <div className="max-w-7xl mx-auto px-6 py-4 flex items-center space-x-4">
          <Button 
            variant="ghost" 
            onClick={() => navigate('/notifications')}
            className="hover:bg-purple-50"
          >
            <ArrowLeft className="h-4 w-4 mr-2" />
            Back
          </Button>
          <div className="flex items-center space-x-3">
            <div className="w-10 h-10 bg-gradient-to-r from-purple-500 to-pink-500 rounded-lg flex items-center justify-center">
              <Clock className="h-5 w-5 text-white" />
            </div>
            <h1 className="text-2xl font-bold bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent">
              Notification History
            </h1>
          </div>
        </div>
      </div>

      <div className="max-w-4xl mx-auto p-6">
        <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
          <CardHeader>
            <CardTitle className="text-purple-700">Recent Notifications</CardTitle>
            <p className="text-gray-600">Last 10 sent notifications</p>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {notifications.map((notification) => (
                <div 
                  key={notification.id}
                  className="border border-purple-100 rounded-lg p-4 hover:shadow-md transition-shadow bg-white/50"
                >
                  <div className="flex items-center justify-between">
                    <div className="flex items-center space-x-3 flex-1">
                      <div className={`p-2 rounded-lg ${getTypeColor(notification.type)}`}>
                        {getTypeIcon(notification.type)}
                      </div>
                      <div className="flex-1 min-w-0">
                        <h3 className="font-semibold text-gray-900 truncate">
                          {notification.title}
                        </h3>
                        <div className="flex items-center space-x-3 mt-1">
                          <Badge 
                            variant="secondary" 
                            className={`${getTypeColor(notification.type)} border-0`}
                          >
                            {notification.type}
                          </Badge>
                          <span className="text-sm text-gray-500">
                            Customer: {notification.customerId}
                          </span>
                          <span className="text-sm text-gray-500">
                            {notification.datetime}
                          </span>
                        </div>
                      </div>
                    </div>
                    <div className="flex items-center space-x-2">
                      {notification.status === 'success' ? (
                        <Badge className="bg-green-100 text-green-700 border-green-200">
                          <CheckCircle className="h-3 w-3 mr-1" />
                          Success
                        </Badge>
                      ) : (
                        <Badge className="bg-red-100 text-red-700 border-red-200">
                          <XCircle className="h-3 w-3 mr-1" />
                          Failed
                        </Badge>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
