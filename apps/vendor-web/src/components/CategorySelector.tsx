import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Check, ChevronsUpDown, Search, X } from "lucide-react";
import { cn } from "@/lib/utils";
import { Button } from '@/components/ui/button';
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { getCategories } from '@/lib/api';
import type { Category } from '@/types/api';

interface CategorySelectorProps {
  selectedCategories: string[];
  setSelectedCategories: React.Dispatch<React.SetStateAction<string[]>>;
}

export function CategorySelector({ selectedCategories, setSelectedCategories }: CategorySelectorProps) {
  const [open, setOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');

  const { data: categoriesData, isLoading: isCategoriesLoading } = useQuery({
    queryKey: ['categories'],
    queryFn: getCategories,
  });

  // Safely access categories data with proper type checking
  const categories: Category[] = categoriesData?.data && Array.isArray(categoriesData.data) 
    ? categoriesData.data 
    : [];

  const handleCategorySelection = (categoryId: string) => {
    setSelectedCategories(current => {
      const currentArray = Array.isArray(current) ? current : [];
      
      if (currentArray.includes(categoryId)) {
        return currentArray.filter(id => id !== categoryId);
      } else {
        return [...currentArray, categoryId];
      }
    });
  };

  const getCategoryName = (categoryId: string) => {
    const category = categories.find((cat: Category) => cat.id === categoryId);
    return category ? category.name : '';
  };

  // Filter categories based on search query
  const filteredCategories = categories.filter((category) =>
    category.name.toLowerCase().includes(searchQuery.toLowerCase())
  );

  return (
    <div className="space-y-2">
      <label className="block text-sm font-medium text-gray-700">
        Categories
      </label>
      {isCategoriesLoading ? (
        <div className="p-2 text-sm text-muted-foreground">Loading categories...</div>
      ) : categories && categories.length > 0 ? (
        <Popover open={open} onOpenChange={setOpen}>
          <PopoverTrigger asChild>
            <Button
              variant="outline"
              role="combobox"
              aria-expanded={open}
              className="w-full justify-between"
            >
              {selectedCategories && selectedCategories.length > 0
                ? `${selectedCategories.length} categories selected`
                : "Select categories..."}
              <ChevronsUpDown className="ml-2 h-4 w-4 shrink-0 opacity-50" />
            </Button>
          </PopoverTrigger>
          <PopoverContent className="w-full p-0">
            <div className="border rounded">
              {/* Search input */}
              <div className="flex items-center border-b px-3 py-2">
                <Search className="mr-2 h-4 w-4 shrink-0 opacity-50" />
                <input
                  className="flex h-10 w-full rounded-md bg-transparent py-3 text-sm outline-none placeholder:text-muted-foreground disabled:cursor-not-allowed disabled:opacity-50"
                  placeholder="Search categories..."
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                />
                {searchQuery && (
                  <X 
                    className="h-4 w-4 shrink-0 opacity-50 cursor-pointer" 
                    onClick={() => setSearchQuery('')}
                  />
                )}
              </div>
              
              {/* Category list */}
              <div className="max-h-60 overflow-y-auto p-1">
                {filteredCategories.length === 0 ? (
                  <div className="py-6 text-center text-sm text-muted-foreground">
                    No category found.
                  </div>
                ) : (
                  filteredCategories.map((category) => (
                    <div
                      key={category.id}
                      className={cn(
                        "flex items-center rounded-sm px-2 py-1.5 text-sm outline-none cursor-pointer",
                        "hover:bg-accent hover:text-accent-foreground",
                        selectedCategories.includes(category.id) && "bg-accent bg-opacity-50"
                      )}
                      onClick={() => handleCategorySelection(category.id)}
                    >
                      <div className={cn(
                        "mr-2 h-4 w-4 flex items-center justify-center rounded-sm border",
                        selectedCategories.includes(category.id) ? "bg-primary border-primary" : "border-input"
                      )}>
                        {selectedCategories.includes(category.id) && (
                          <Check className="h-3 w-3 text-primary-foreground" />
                        )}
                      </div>
                      {category.name}
                    </div>
                  ))
                )}
              </div>
            </div>
          </PopoverContent>
        </Popover>
      ) : (
        <div className="p-2 border rounded text-sm text-muted-foreground">
          No categories available. Please add some categories first.
        </div>
      )}
      
      {/* Display selected categories */}
      {selectedCategories && selectedCategories.length > 0 && (
        <div className="mt-2 flex flex-wrap gap-2">
          {selectedCategories.map(categoryId => {
            const categoryName = getCategoryName(categoryId);
            return categoryName ? (
              <div 
                key={categoryId} 
                className="bg-gray-100 px-2 py-1 rounded flex items-center gap-1"
              >
                {categoryName}
                <X 
                  className="h-3 w-3 cursor-pointer hover:text-red-500" 
                  onClick={() => handleCategorySelection(categoryId)}
                />
              </div>
            ) : null;
          })}
        </div>
      )}
    </div>
  );
}