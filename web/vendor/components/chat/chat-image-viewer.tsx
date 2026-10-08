"use client";

import { Dialog, DialogContent, DialogTitle } from "@/components/ui/dialog";

type ChatImageViewerProps = { url: string | null; onClose: () => void };

export function ChatImageViewer({ url, onClose }: ChatImageViewerProps) {
  return (
    <Dialog open={url !== null} onOpenChange={(open) => (open ? undefined : onClose())}>
      <DialogContent className="max-w-3xl p-2">
        <DialogTitle className="sr-only">Photo</DialogTitle>
        {/* eslint-disable-next-line @next/next/no-img-element */}
        {url ? <img src={url} alt="Photo sent in the chat" className="max-h-[80vh] w-full rounded-lg object-contain" /> : null}
      </DialogContent>
    </Dialog>
  );
}
