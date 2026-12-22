
import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Plus, Pencil, Trash2, Check, X, FolderIcon, Tag } from 'lucide-react';
import { Card, CardContent, CardFooter, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger, DialogFooter, DialogDescription } from '@/components/ui/dialog';
import { FileUpload } from '@/components/FileUpload';
import { Badge } from '@/components/ui/badge';
import { motion } from 'framer-motion';
import { toast } from 'sonner';
import { getCategories, addCategory, updateCategory, deleteCategory } from '@/lib/api';
import type { Category } from '@/types/api';

export default function Categories() {
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isDeleteModalOpen, setIsDeleteModalOpen] = useState(false);
  const [editingCategory, setEditingCategory] = useState<Category | null>(null);
  const [deletingCategory, setDeletingCategory] = useState<Category | null>(null);
  const [name, setName] = useState('');
  const [imageUrl, setImageUrl] = useState('');
  
  const queryClient = useQueryClient();
  
  const { data, isLoading } = useQuery({
    queryKey: ['categories'],
    queryFn: getCategories,
  });

  const categories = Array.isArray(data?.data) ? data?.data : [];

  const addMutation = useMutation({
    mutationFn: addCategory,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['categories'] });
      setIsAddModalOpen(false);
      setName('');
      setImageUrl('');
      toast.success('Category added successfully');
    },
    onError: () => {
      toast.error('Failed to add category');
    },
  });

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: string; data: any }) => updateCategory(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['categories'] });
      setEditingCategory(null);
      toast.success('Category updated successfully');
    },
    onError: () => {
      toast.error('Failed to update category');
    },
  });

  const deleteMutation = useMutation({
    mutationFn: deleteCategory,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['categories'] });
      toast.success('Category deleted successfully');
      setIsDeleteModalOpen(false);
      setDeletingCategory(null);
    },
    onError: () => {
      toast.error('Failed to delete category');
    },
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name || !imageUrl) {
      toast.error('Please fill all fields');
      return;
    }
    
    if (editingCategory) {
      updateMutation.mutate({
        id: editingCategory.id,
        data: { name, imageUrl, isActive: editingCategory.isActive }
      });
    } else {
      addMutation.mutate({ name, imageUrl });
    }
  };

  // Animation variants
  const container = {
    hidden: { opacity: 0 },
    show: {
      opacity: 1,
      transition: {
        staggerChildren: 0.1
      }
    }
  };
  
  const item = {
    hidden: { y: 20, opacity: 0 },
    show: { y: 0, opacity: 1 }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <h1 className="text-2xl font-bold bg-gradient-to-r from-blue-600 to-violet-500 bg-clip-text text-transparent">Categories</h1>
        <Dialog open={isAddModalOpen || !!editingCategory} 
               onOpenChange={(open) => {
                 if (!open) {
                   setIsAddModalOpen(false);
                   setEditingCategory(null);
                   setName('');
                   setImageUrl('');
                 }
               }}>
          <DialogTrigger asChild>
            <Button 
              onClick={() => setIsAddModalOpen(true)}
              className="bg-gradient-to-r from-blue-500 to-violet-600 hover:from-blue-600 hover:to-violet-700 transition-all shadow-md hover:shadow-lg"
            >
              <Plus className="w-4 h-4 mr-2" />
              Add Category
            </Button>
          </DialogTrigger>
          <DialogContent className="sm:max-w-md">
            <DialogHeader>
              <DialogTitle className="text-xl flex items-center gap-2">
                {editingCategory ? (
                  <><Pencil className="h-5 w-5 text-blue-500" /> Edit Category</>
                ) : (
                  <><Plus className="h-5 w-5 text-green-500" /> Add New Category</>
                )}
              </DialogTitle>
              <DialogDescription>
                {editingCategory 
                  ? "Update your category details below." 
                  : "Create a new category to organize your products."}
              </DialogDescription>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="space-y-2">
                <label htmlFor="category-name" className="text-sm font-medium">
                  Category Name
                </label>
                <Input
                  id="category-name"
                  placeholder="Enter category name"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  className="focus:ring-2 focus:ring-blue-500/30"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium">
                  Category Image
                </label>
                <div className="bg-gray-50 p-4 rounded-lg border border-dashed border-gray-300">
                  {imageUrl && (
                    <div className="mb-3 flex justify-center">
                      <div className="relative w-32 h-32 rounded-lg overflow-hidden border border-gray-200 shadow-sm">
                        <img src={imageUrl} alt="Category" className="w-full h-full object-cover" />
                        <button
                          type="button"
                          onClick={() => setImageUrl('')}
                          className="absolute top-1 right-1 bg-white/80 hover:bg-white rounded-full p-1 text-gray-600 hover:text-red-500"
                        >
                          <X className="w-4 h-4" />
                        </button>
                      </div>
                    </div>
                  )}
                  <FileUpload onUploadComplete={(url) => setImageUrl(url)} />
                </div>
              </div>
              <DialogFooter className="pt-2">
                <Button 
                  type="button"
                  variant="outline" 
                  onClick={() => {
                    setIsAddModalOpen(false);
                    setEditingCategory(null);
                    setName('');
                    setImageUrl('');
                  }}
                >
                  Cancel
                </Button>
                <Button 
                  type="submit"
                  className={editingCategory 
                    ? "bg-blue-600 hover:bg-blue-700" 
                    : "bg-gradient-to-r from-blue-500 to-violet-600"
                  }
                >
                  {editingCategory ? 'Update' : 'Add'} Category
                </Button>
              </DialogFooter>
            </form>
          </DialogContent>
        </Dialog>
      </div>

      {isLoading ? (
        <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
          {Array.from({ length: 6 }).map((_, i) => (
            <Card key={i} className="overflow-hidden animate-pulse">
              <div className="aspect-video bg-muted"></div>
              <CardHeader>
                <div className="h-5 bg-muted rounded"></div>
              </CardHeader>
              <CardContent>
                <div className="h-4 bg-muted rounded w-1/3"></div>
              </CardContent>
            </Card>
          ))}
        </div>
      ) : categories.length === 0 ? (
        <div className="flex flex-col items-center justify-center p-12 bg-gradient-to-b from-gray-50 to-gray-100 border border-dashed rounded-lg">
          <div className="bg-white p-4 rounded-full shadow-md mb-6">
            <FolderIcon className="w-12 h-12 text-blue-500" />
          </div>
          <h3 className="text-xl font-semibold mb-2 text-gray-800">No Categories Found</h3>
          <p className="text-muted-foreground text-center max-w-md mb-6">
            Start organizing your products by creating categories. Each category helps customers find what they're looking for!
          </p>
          <Button 
            onClick={() => setIsAddModalOpen(true)} 
            className="bg-gradient-to-r from-blue-500 to-violet-600 shadow-md hover:shadow-lg"
            size="lg"
          >
            <Plus className="w-4 h-4 mr-2" /> Create Your First Category
          </Button>
        </div>
      ) : (
        <motion.div 
          className="grid gap-6 md:grid-cols-2 lg:grid-cols-3"
          variants={container}
          initial="hidden"
          animate="show"
        >
          {categories.map((category: Category) => (
            <motion.div key={category.id} variants={item}>
              <Card className="overflow-hidden border border-gray-200 transition-all duration-300 hover:shadow-md group">
                <div className="aspect-video relative overflow-hidden bg-gradient-to-tr from-gray-50 to-white">
                  <img
                    src={category.imageUrl}
                    alt={category.name}
                    className="h-full w-full object-cover transition-transform duration-300 group-hover:scale-105"
                    onError={(e) => {
                      e.currentTarget.src = "/placeholder.svg";
                    }}
                  />
                  <Badge 
                    className="absolute top-3 right-3 bg-white/90 backdrop-blur-sm text-gray-800 font-medium"
                    variant="outline"
                  >
                    {category.productCount} {category.productCount === 1 ? 'product' : 'products'}
                  </Badge>
                </div>
                <CardHeader className="pb-2">
                  <CardTitle className="flex justify-between items-center">
                    <span className="flex items-center gap-1">
                      <Tag className="h-4 w-4 text-blue-500" />
                      {category.name}
                    </span>
                    <Badge variant={category.isActive ? "success" : "destructive"} className="text-xs">
                      {category.isActive ? 'Active' : 'Inactive'}
                    </Badge>
                  </CardTitle>
                </CardHeader>
                <CardFooter>
                  <div className="flex w-full gap-2">
                    <Button
                      variant="outline"
                      className="flex-1 border-blue-200 text-blue-700 hover:bg-blue-50 hover:border-blue-300"
                      onClick={() => {
                        setEditingCategory(category);
                        setName(category.name);
                        setImageUrl(category.imageUrl);
                      }}
                    >
                      <Pencil className="w-4 h-4 mr-2" />
                      Edit
                    </Button>
                    <Button
                      variant="outline"
                      className="flex-1 border-red-200 text-red-600 hover:bg-red-50 hover:border-red-300"
                      onClick={() => {
                        setDeletingCategory(category);
                        setIsDeleteModalOpen(true);
                      }}
                    >
                      <Trash2 className="w-4 h-4 mr-2" />
                      Delete
                    </Button>
                  </div>
                </CardFooter>
              </Card>
            </motion.div>
          ))}
        </motion.div>
      )}

      {/* Delete Confirmation Dialog */}
      <Dialog open={isDeleteModalOpen} onOpenChange={setIsDeleteModalOpen}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle className="text-red-600 flex items-center gap-2">
              <Trash2 className="h-5 w-5" />
              Delete Category
            </DialogTitle>
            <DialogDescription>
              Are you sure you want to delete the category "{deletingCategory?.name}"? This action cannot be undone.
              {deletingCategory?.productCount ? (
                <p className="mt-2 text-red-500 font-medium">
                  Warning: This category contains {deletingCategory.productCount} products.
                </p>
              ) : null}
            </DialogDescription>
          </DialogHeader>
          <DialogFooter className="sm:justify-end">
            <Button
              type="button"
              variant="outline"
              onClick={() => {
                setIsDeleteModalOpen(false);
                setDeletingCategory(null);
              }}
            >
              Cancel
            </Button>
            <Button
              type="button"
              variant="destructive"
              onClick={() => {
                if (deletingCategory) {
                  deleteMutation.mutate(deletingCategory.id);
                }
              }}
            >
              Delete Category
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
