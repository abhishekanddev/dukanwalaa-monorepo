
import React, { useState } from 'react';
import { useMutation } from '@tanstack/react-query';
import { useForm } from 'react-hook-form';
import { sendNotifications } from '@/lib/api';
import { Customer } from '@/types/api';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { toast } from 'sonner';
import { Form, FormControl, FormField, FormItem, FormLabel, FormMessage } from '@/components/ui/form';
import { Avatar } from '@/components/ui/avatar';
import { Checkbox } from '@/components/ui/checkbox';
import { ImageUploader } from '@/components/ImageUploader';
import { ScrollArea } from '@/components/ui/scroll-area';

interface NotificationFormProps {
  customers: Customer[];
  onSuccess?: () => void;
}

interface FormData {
  title: string;
  body: string;
  imageUrl?: string;
  customerIds: string[];
  sendToAll: boolean;
}

export function NotificationForm({ customers, onSuccess }: NotificationFormProps) {
  const [images, setImages] = useState<string[]>([]);
  
  const form = useForm<FormData>({
    defaultValues: {
      title: '',
      body: '',
      imageUrl: '',
      customerIds: customers.map(c => c.id),
      sendToAll: customers.length > 0,
    }
  });

  const mutation = useMutation({
    mutationFn: sendNotifications,
    onSuccess: (data) => {
      toast.success(`Notification sent to ${data.data.sentTokens} customers`);
      if (onSuccess) onSuccess();
    },
    onError: (error) => {
      console.error('Error sending notification:', error);
      toast.error('Failed to send notification');
    }
  });

  const onSubmit = (data: FormData) => {
    // Create payload
    const payload = {
      title: data.title,
      body: data.body,
      customerIds: data.customerIds,
    };
    
    // Only add imageUrl if we have one
    if (data.imageUrl && data.imageUrl.trim() !== '') {
      mutation.mutate({
        ...payload,
        imageUrl: data.imageUrl
      });
    } else {
      mutation.mutate(payload);
    }
  };

  const handleImageUpload = (url: string) => {
    // Add the image URL to our images array
    setImages([url]);
    // Also set it in the form
    form.setValue('imageUrl', url);
  };

  const handleRemoveImage = (index: number) => {
    setImages([]);
    form.setValue('imageUrl', '');
  };

  // Toggle individual customer selection
  const toggleCustomer = (customerId: string, checked: boolean) => {
    const currentIds = form.getValues('customerIds');
    
    if (checked) {
      form.setValue('customerIds', [...currentIds, customerId]);
    } else {
      form.setValue('customerIds', currentIds.filter(id => id !== customerId));
    }
    
    // Update sendToAll based on if all customers are selected
    const allSelected = form.getValues('customerIds').length === customers.length;
    form.setValue('sendToAll', allSelected);
  };

  // Toggle all customers
  const toggleAllCustomers = (checked: boolean) => {
    form.setValue('sendToAll', checked);
    
    if (checked) {
      form.setValue('customerIds', customers.map(c => c.id));
    } else {
      form.setValue('customerIds', []);
    }
  };

  // This function prevents the default form submission behavior
  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    form.handleSubmit(onSubmit)(e);
  };

  return (
    <ScrollArea className="h-[calc(100vh-120px)]">
      <div className="px-1 py-2">
        <Form {...form}>
          <form onSubmit={handleSubmit} className="space-y-4">
            <FormField
              control={form.control}
              name="title"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Notification Title</FormLabel>
                  <FormControl>
                    <Input placeholder="Enter notification title" {...field} />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )}
            />

            <FormField
              control={form.control}
              name="body"
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Notification Message</FormLabel>
                  <FormControl>
                    <Textarea 
                      placeholder="Enter message content" 
                      className="h-24" 
                      {...field} 
                    />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )}
            />

            <div className="space-y-2">
              <FormLabel>Notification Image (Optional)</FormLabel>
              <div className="max-w-full overflow-hidden">
                <ImageUploader 
                  images={images} 
                  onUploadComplete={handleImageUpload} 
                  onRemoveImage={handleRemoveImage} 
                />
                {form.watch('imageUrl') && (
                  <div className="mt-2">
                    <img 
                      src={form.watch('imageUrl')} 
                      alt="Notification Image" 
                      className="max-h-32 rounded border" 
                    />
                  </div>
                )}
              </div>
            </div>

            <div className="border rounded-md p-4">
              <div className="flex items-center mb-4">
                <Checkbox
                  id="select-all"
                  checked={form.watch('sendToAll')}
                  onCheckedChange={(checked) => toggleAllCustomers(checked === true)}
                />
                <label htmlFor="select-all" className="ml-2 text-sm font-medium">
                  Select All Recipients ({customers.length})
                </label>
              </div>

              <ScrollArea className="max-h-60">
                <div className="space-y-2 pr-4">
                  {customers.map((customer) => (
                    <div key={customer.id} className="flex items-center space-x-2 py-2 border-b">
                      <Checkbox
                        id={`customer-${customer.id}`}
                        checked={form.watch('customerIds').includes(customer.id)}
                        onCheckedChange={(checked) => toggleCustomer(customer.id, checked === true)}
                      />
                      
                      <div className="flex items-center space-x-2">
                        <Avatar>
                          <div className="bg-gray-100 w-full h-full flex items-center justify-center text-gray-500">
                            {customer.firstName.charAt(0).toUpperCase()}
                          </div>
                        </Avatar>
                        <div>
                          <div className="text-sm font-medium">{customer.displayName}</div>
                          <div className="text-xs text-gray-500">{customer.mobile}</div>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </ScrollArea>
            </div>

            <div className="flex justify-end pt-4">
              <Button
                type="submit"
                disabled={mutation.isPending || form.watch('customerIds').length === 0}
              >
                {mutation.isPending ? 'Sending...' : 'Send Notification'}
              </Button>
            </div>
          </form>
        </Form>
      </div>
    </ScrollArea>
  );
}
