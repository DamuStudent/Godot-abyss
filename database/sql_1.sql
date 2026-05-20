SELECT * FROM weapons WHERE weapon_minimum_rarity <= 2 
		 AND ( 
			 ',' || weapon_drop_scenarios || ',' LIKE '%,1,%'  
			 OR ',' || weapon_drop_scenarios || ',' LIKE '1,%'
			 OR ',' || weapon_drop_scenarios || ',' LIKE '%,1' 
			 OR weapon_drop_scenarios = '1'  
		 )