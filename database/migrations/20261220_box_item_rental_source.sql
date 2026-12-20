-- Identify fish cargo transferred from rental vehicles so /myfish can show it separately.
ALTER TABLE `box_item_items`
    ADD COLUMN `source_type` VARCHAR(16) NOT NULL DEFAULT 'normal' AFTER `item_type`;
