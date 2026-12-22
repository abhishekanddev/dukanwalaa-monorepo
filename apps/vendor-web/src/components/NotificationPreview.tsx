
import React from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Eye, Smartphone } from 'lucide-react';

interface Props {
  data: any;
  deeplink: string;
}

export function NotificationPreview({ data, deeplink }: Props) {
  return (
    <div className="sticky top-24 space-y-6">
      {/* Mobile Preview */}
      <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
        <CardHeader className="pb-4">
          <CardTitle className="flex items-center space-x-2 text-purple-700">
            <Smartphone className="h-5 w-5" />
            <span>Mobile Preview</span>
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="bg-gray-900 rounded-2xl p-4 max-w-sm mx-auto">
            <div className="bg-white rounded-lg p-3 shadow-lg">
              <div className="flex items-start space-x-3">
                <div className="w-8 h-8 bg-gradient-to-r from-purple-500 to-pink-500 rounded-lg flex items-center justify-center flex-shrink-0">
                  <span className="text-white text-xs font-bold">DW</span>
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between">
                    <p className="text-sm font-semibold text-gray-900 truncate">
                      {data.title || 'Notification Title'}
                    </p>
                    <span className="text-xs text-gray-500">now</span>
                  </div>
                  <p className="text-sm text-gray-600 mt-1 line-clamp-2">
                    {data.body || 'Notification body will appear here...'}
                  </p>
                  {data.imageUrl && (
                    <div className="mt-2">
                      <img 
                        src={data.imageUrl} 
                        alt="Notification" 
                        className="w-full h-24 object-cover rounded"
                      />
                    </div>
                  )}
                </div>
              </div>
            </div>
          </div>
        </CardContent>
      </Card>

      {/* JSON Payload Preview */}
      <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
        <CardHeader className="pb-4">
          <CardTitle className="flex items-center space-x-2 text-purple-700">
            <Eye className="h-5 w-5" />
            <span>JSON Payload</span>
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="bg-gray-50 rounded-lg p-4 max-h-96 overflow-auto">
            <pre className="text-xs text-gray-800 whitespace-pre-wrap">
              {JSON.stringify({ ...data, deeplink }, null, 2)}
            </pre>
          </div>
        </CardContent>
      </Card>

      {/* Deeplink Preview */}
      <Card className="border-0 shadow-lg bg-white/70 backdrop-blur-sm">
        <CardHeader className="pb-4">
          <CardTitle className="text-purple-700">Deeplink</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="bg-blue-50 border border-blue-200 rounded-lg p-3">
            <code className="text-sm text-blue-700 break-all">
              {deeplink || 'Deeplink will be generated based on your selection'}
            </code>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
