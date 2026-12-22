
import React from 'react';
import { Button } from '@/components/ui/button';
import { FileUpload } from '@/components/FileUpload';

interface ImageUploaderProps {
  images: string[];
  onUploadComplete: (url: string) => void;
  onRemoveImage: (index: number) => void;
}

export function ImageUploader({ images, onUploadComplete, onRemoveImage }: ImageUploaderProps) {
  return (
    <div className="space-y-2">
      <div className="flex gap-2 flex-wrap">
        {images.map((url, index) => (
          <div key={index} className="relative">
            <img src={url} alt={`Image ${index + 1}`} className="w-24 h-24 object-cover rounded" />
            <button
              type="button"
              onClick={() => onRemoveImage(index)}
              className="absolute -top-2 -right-2 bg-red-500 text-white rounded-full w-6 h-6 flex items-center justify-center"
            >
              ×
            </button>
          </div>
        ))}
      </div>
      <FileUpload onUploadComplete={onUploadComplete} />
    </div>
  );
}
