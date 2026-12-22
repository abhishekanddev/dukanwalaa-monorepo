
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogFooter,
} from "@/components/ui/dialog"
import { Button } from "@/components/ui/button"
import { Textarea } from "@/components/ui/textarea"
import { useState } from "react"

const rejectionReasons = [
  "We are not delivering in your area",
  "Items are out of stock",
  "Unfortunately we are closed today",
  "Unable to process order at this time",
  "Delivery partner not available in your area",
  "Technical issues with order processing"
]

interface RejectOrderDialogProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  onConfirm: (reason: string) => void
}

export function RejectOrderDialog({ 
  open, 
  onOpenChange, 
  onConfirm 
}: RejectOrderDialogProps) {
  const [reason, setReason] = useState("")

  const handleConfirm = () => {
    onConfirm(reason)
    onOpenChange(false)
    setReason("")
  }

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-[425px]">
        <DialogHeader>
          <DialogTitle>Reject Order</DialogTitle>
        </DialogHeader>
        <div className="grid gap-4 py-4">
          <div className="space-y-2">
            <p className="text-sm font-medium">Select a reason or write your own:</p>
            <div className="grid grid-cols-1 gap-2">
              {rejectionReasons.map((suggestion) => (
                <Button
                  key={suggestion}
                  variant="outline"
                  className="justify-start"
                  onClick={() => setReason(suggestion)}
                >
                  {suggestion}
                </Button>
              ))}
            </div>
          </div>
          <Textarea
            placeholder="Enter rejection reason..."
            value={reason}
            onChange={(e) => setReason(e.target.value)}
          />
        </div>
        <DialogFooter>
          <Button variant="outline" onClick={() => onOpenChange(false)}>
            Cancel
          </Button>
          <Button 
            variant="destructive" 
            onClick={handleConfirm}
            disabled={!reason.trim()}
          >
            Reject Order
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
