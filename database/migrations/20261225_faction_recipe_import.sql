-- Import legacy Gun/Drug/Food recipe configuration into the generic recipe model.
-- Safe to rerun: each import checks for an existing matching output recipe.

INSERT INTO faction_craft_recipes
    (faction_id,table_type,output_kind,storage_type,output_key,output_quantity,output_model,
     output_weight,ammo_quantity,cooldown_seconds,enabled)
SELECT r.faction_id,
       CASE f.type WHEN 'PD' THEN 'GUN' ELSE 'DRUG' END,
       CASE f.type WHEN 'PD' THEN 'WEAPON' ELSE 'ITEM' END,
       CASE f.type WHEN 'PD' THEN 'WEAPON' ELSE 'MEDICINE' END,
       r.output_item,
       GREATEST(r.batch_size,1),
       0,
       CASE WHEN f.type='PD' THEN
            CASE r.recipe_key WHEN '3' THEN 500 WHEN '24' THEN 1000 WHEN '22' THEN 900 WHEN '29' THEN 3000 WHEN '31' THEN 3500 WHEN '34' THEN 6000 ELSE 0 END
            ELSE 5 END,
       CASE r.recipe_key WHEN '24' THEN 100 WHEN '22' THEN 100 WHEN '29' THEN 120 WHEN '31' THEN 120 WHEN '34' THEN 30 ELSE 0 END,
       r.cooldown_seconds,
       1
FROM faction_recipes r
JOIN factions f ON f.id=r.faction_id AND f.is_active=1
WHERE f.type IN ('PD','MD')
  AND NOT EXISTS (
      SELECT 1 FROM faction_craft_recipes n
      WHERE n.faction_id=r.faction_id
        AND n.table_type=CASE f.type WHEN 'PD' THEN 'GUN' ELSE 'DRUG' END
        AND n.output_key=r.output_item
  );

-- Move legacy PD component/material costs into independent ingredient rows.
INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'COMPONENT','COMPONENT',r.component_cost
FROM faction_craft_recipes n
JOIN faction_recipes r
  ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='GUN' AND r.component_cost>0;

INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'MATERIAL','MATERIAL',r.material_cost
FROM faction_craft_recipes n
JOIN faction_recipes r
  ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='GUN' AND r.material_cost>0;

-- Move legacy MD marijuana cost to an ingredient.
INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'DRUG_RAW','Marijuana',r.marijuana_cost
FROM faction_craft_recipes n
JOIN faction_recipes r
  ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='DRUG' AND r.marijuana_cost>0;

-- Import food outputs under their real Storage item key, without a separate product name.
INSERT INTO faction_craft_recipes
    (faction_id,table_type,output_kind,storage_type,output_key,output_quantity,output_model,
     output_weight,ammo_quantity,cooldown_seconds,enabled)
SELECT r.faction_id,'FOOD','ITEM','FOOD_READY',r.output_item,
       GREATEST(r.output_quantity,1),r.output_model,r.output_weight,0,r.cooldown_seconds,r.active
FROM faction_food_recipes r
JOIN factions f ON f.id=r.faction_id AND f.is_active=1 AND f.type='RESTO'
WHERE r.active=1
  AND NOT EXISTS (
      SELECT 1 FROM faction_craft_recipes n
      WHERE n.faction_id=r.faction_id AND n.table_type='FOOD'
        AND n.output_key=r.output_item
  );

INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'FOOD_MATERIAL','Fish',r.fish_cost
FROM faction_craft_recipes n
JOIN faction_food_recipes r ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='FOOD' AND r.fish_cost>0;

INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'FOOD_MATERIAL','Beef',r.beef_cost
FROM faction_craft_recipes n
JOIN faction_food_recipes r ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='FOOD' AND r.beef_cost>0;

INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'FOOD_MATERIAL','Water',r.water_cost
FROM faction_craft_recipes n
JOIN faction_food_recipes r ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='FOOD' AND r.water_cost>0;

INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'FOOD_MATERIAL','Milk',r.milk_cost
FROM faction_craft_recipes n
JOIN faction_food_recipes r ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='FOOD' AND r.milk_cost>0;

INSERT IGNORE INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity)
SELECT n.id,'FOOD_MATERIAL','Bread',r.bread_cost
FROM faction_craft_recipes n
JOIN faction_food_recipes r ON r.faction_id=n.faction_id AND r.output_item=n.output_key
WHERE n.table_type='FOOD' AND r.bread_cost>0;

-- Backfill weapon settings based on imported recipes. This keeps ammo configurable.
INSERT INTO faction_weapon_settings(faction_id,weapon_id,ammo_per_take,enabled)
SELECT faction_id,CAST(output_key AS UNSIGNED),MAX(ammo_quantity),1
FROM faction_craft_recipes
WHERE output_kind='WEAPON' AND output_key REGEXP '^[0-9]+$'
GROUP BY faction_id,CAST(output_key AS UNSIGNED)
ON DUPLICATE KEY UPDATE ammo_per_take=VALUES(ammo_per_take),enabled=1;

-- Verification.
SELECT faction_id,table_type,output_kind,COUNT(*) AS recipe_count
FROM faction_craft_recipes
GROUP BY faction_id,table_type,output_kind
ORDER BY faction_id,table_type,output_kind;

SELECT recipe_id,COUNT(*) AS ingredient_count
FROM faction_craft_ingredients
GROUP BY recipe_id
ORDER BY recipe_id;
