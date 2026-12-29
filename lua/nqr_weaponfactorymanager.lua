local ids_unit = Idstring("unit")



function WeaponFactoryManager:update_weapon_stock_config(factory_id, custom_configs, unit)
	--local wep_base = unit:base()
	--if 1 then return end

	local wep_base = unit:base()
	--if wep_base._stock_shoulderable then return end
	--log("WeaponFactoryManager:update_weapon_stock_config")
	if not (alive(unit) and unit:base() and unit:base()._factory_id == factory_id and unit:base()._assembly_complete) then return end
	--Utils.PrintTable(custom_configs)

	local selection_index = tweak_data.weapon[wep_base._name_id].use_data.selection_index
	local default_config = { fold = 2-selection_index, length = 0, height = 0, cheek = 0 }

	for i, k in pairs(wep_base._blueprint) do
		local stock = wep_base._parts[k]
		local stock_tweak = managers.weapon_factory:get_part_data_by_part_id_from_weapon(k, factory_id, wep_base._blueprint)
		local stock_data = stock_tweak and stock_tweak.stock_data
		if stock_data then
			local adjustable = stock_tweak.stats.adjustable
			local custom_config = custom_configs and custom_configs[k] and managers.blackmarket:get_custom_config_from_string(custom_configs[k])
			custom_config = next(custom_config or {}) and custom_config
			local config = wep_base._stock_config or custom_config or default_config
			local lateral, folded, added_length, length_to_add, cheek_to_add, shoulderable = self:get_stock_data(stock_data, config)

			if stock_data.objects then
				local obj_unfolded = stock.unit:get_object(Idstring(stock_data.objects[1]))
				local obj_folded = stock.unit:get_object(Idstring(stock_data.objects[2]))

				if obj_unfolded and obj_folded then
					obj_unfolded:set_visibility(not folded)
					obj_folded:set_visibility(folded)
				end
			elseif stock_tweak.stats.foldable then
				if managers.menu_scene then
					if folded then
						local wep_tweak = wep_base:weapon_tweak_data()
						wep_base:tweak_data_anim_stop("unequip")
						wep_base:tweak_data_anim_play(wep_tweak.folding[4] or "equip", 0, wep_tweak.folding[5] or 0.1, true)
					else
						wep_base:tweak_data_anim_stop("equip")
						wep_base:tweak_data_anim_play("unequip", 0, 0.1)
					end
				end
			else
				stock.unit:set_local_rotation(stock_data.move and (folded and stock_data.move[1] or stock_data.move[3]) or Rotation(0,0,0))
				stock.unit:set_local_position((stock_data.move and (folded and stock_data.move[2] or stock_data.move[4]) or Vector3(0,0,0)) + Vector3(0,lateral and adjustable and -length_to_add or 0,0))

				local stock_addons = managers.weapon_factory:get_parts_from_weapon_by_type_or_perk("stock_addon", factory_id, wep_base._blueprint)
				for i, k in pairs(stock_addons or {}) do
					local stock_addon = wep_base._parts[k]
					--stock.unit:set_local_rotation((folded and stock_data.move[1]) or stock_data.move[3] or Rotation(0,0,0))
					stock_addon.unit:set_local_position(Vector3(0,-length_to_add,0))
				end

				if stock_tweak.adds then
					for _, add_part_id in ipairs(stock_tweak.adds) do
						local stock_add = wep_base._parts[add_part_id]
						if stock_add then
							local stock_add_tweak = managers.weapon_factory:get_part_data_by_part_id_from_weapon(add_part_id, factory_id, wep_base._blueprint)
							if stock_add_tweak.type=="stock_butt" then
								stock_add.unit:set_local_position(Vector3(0,-length_to_add,0))
							elseif stock_add_tweak.type=="stock_cheek" then
								stock_add.unit:set_local_position(Vector3(0,0,cheek_to_add))
							end
						end
					end
				end
			end

			if not managers.menu_scene or managers.blackmarket._temp_equips then
				wep_base._stock_config = config
				wep_base._shouldered = not folded
				wep_base._stock_shoulderable = shoulderable
				wep_base._stock_added_length = lateral and adjustable and added_length or 0
				--wep_base._stock_added_height = 
				wep_base._stock_added_cheek = cheek_to_add
				wep_base.nofold_0 = stock_tweak.nofold_0
				wep_base.nofold_1 = stock_tweak.nofold_1

				wep_base._length = wep_base._max_length - (not wep_base._shouldered and wep_base._stock_length or 0)
			end
		end

		wep_base._has_stock = wep_base._has_stock or (
			(stock_tweak.stats and stock_tweak.stats.shouldered)
			or (stock_data and (stock_data.move or stock_data.objects))
		)
	end
end

function WeaponFactoryManager:get_stock_data(stock_data, config)
	config.length = config.length or 0 --failsafe
	config.height = config.height or 0 --failsafe
	config.cheek = config.cheek or 0 --failsafe
	local folded = (stock_data.state or config.fold)==1
	local length_data = stock_data.length or {}
	local lateral = stock_data.move and stock_data.move[1]:yaw()==0
	local start_length = length_data.start_l or 0
	local added_length = (config.length)*(length_data.step_l or 0)
	local length_to_add = (not (lateral and folded) and ((length_data.first_l or 0) + added_length) or 0) + start_length
	local cheek_data = stock_data.cheek or {}
	local cheek_to_add = (config.cheek)*(cheek_data.step_h or 0)
	local shoulderable = not stock_data.state and (stock_data.move or stock_data.objects)

	return lateral, folded, added_length, length_to_add, cheek_to_add, shoulderable
end



--OVERRIDE SUPPORT
function WeaponFactoryManager:get_sound_switch(switch_group, factory_id, blueprint)
	local factory = tweak_data.weapon.factory
	local assembled_blueprint = self:get_assembled_blueprint(factory_id, blueprint)
	local forbidden = self:_get_forbidden_parts(factory_id, blueprint)
	local override = self:_get_override_parts(factory_id, assembled_blueprint)
	local part = nil

	for _, part_id in ipairs(blueprint) do
		part = self:_part_data(part_id, factory_id, override)

		if not forbidden[part_id] and part.sound_switch and part.sound_switch[switch_group] then
			return part.sound_switch[switch_group]
		end
	end

	return nil
end



function WeaponFactoryManager:get_part_desc_by_part_id_from_weapon(part_id, factory_id, blueprint)
	local factory = tweak_data.weapon.factory
	local override = self:_get_override_parts(factory_id, blueprint)
	local part = self:_part_data(part_id, factory_id, override)
	local desc_id = part.desc_id or tweak_data.blackmarket.weapon_mods[part_id].desc_id
	local params = {
		BTN_GADGET = managers.localization:btn_macro("weapon_gadget", true),
		BTN_BIPOD = managers.localization:btn_macro("deploy_bipod", true)
	}

	local result = ""
	--[[if managers.menu:is_pc_controller() and managers.localization:exists(desc_id .. "_pc") then
		result = managers.localization:text(desc_id .. "_pc", params).." "
	elseif managers.localization:exists(desc_id) then
		result = managers.localization:text(desc_id, params).." "
	elseif Application:production_build() then
		result = managers.localization:text(desc_id).." "
	end]]

	local stock_data = ""
	if part.stock_data and (part.stock_data.move or part.stock_data.objects) then
		local btn = BLT.Keybinds:get_keybind("nqr_key_stock")
		btn = btn and btn:Key() or btn

		local params = { BTN_FOLD = "["..string.capitalize(tostring(btn)).."]" }
		stock_data = stock_data..managers.localization:text("bm_wp_stock_foldable", params).." "
	end

	local gadget_data = ""
	if part.perks and table.contains(part.perks, "gadget") then
		gadget_data = gadget_data..managers.localization:text("bm_wp_upg_fl_ass_smg_sho_surefire_desc").." "
	end

	local secondsight_data = ""
	if part.sub_type=="second_sight" then
		secondsight_data = secondsight_data..managers.localization:text("bm_wpn_fps_upg_o_45iron_desc").." "
	end

	local piggyback_data = ""
	if part.desc_id=="bm_wp_upg_o_piggyback_desc" then
		piggyback_data = piggyback_data..managers.localization:text(part.desc_id, { BTN_GADGET = managers.localization:btn_macro("weapon_gadget", true) }).." "
	end
	if part.piggyback_height then
		piggyback_data = piggyback_data..managers.localization:text("bm_wp_upg_o_canpiggyback_desc").." "
	end

	local properties = ""
	if part.sub_type=="stock_adapter" then properties = properties..managers.localization:text("bm_wp_stock_adapter_desc").." " end
	if part.type=="stock" and not part.stats.shouldered then properties = properties..managers.localization:text("bm_wp_not_a_stock_desc").." " end

	result = result .. (result~="" and "\n\n" or "")



	local md_code_desc = ""
	for i, k in pairs((part.stats and part.stats.md_code) or {}) do
		local lookup = {
			"supp",
			"flash",
			"comp",
			"brake",
			"can",
		}
		if k~=0 and lookup[i] then md_code_desc = md_code_desc..managers.localization:text("bm_md_"..lookup[i])..": "..k.."\n" end
	end
	md_code_desc = md_code_desc .. (md_code_desc~="" and "\n" or "")

	local gadget_power_desc = ""
	for i, k in pairs(part.stats.gadget_power or {}) do
		local lookup = {
			laser = true,
			flashlight = true,
		}
		if lookup[i] then gadget_power_desc = gadget_power_desc..managers.localization:text("bm_gadget_power_"..i)..": "..k.."\n" end
	end
	gadget_power_desc = gadget_power_desc .. (gadget_power_desc~="" and "\n" or "")

	local melee_damage_desc = ""
	local dmg_types = part.stats and part.stats.damage_types
	if dmg_types then
		melee_damage_desc = melee_damage_desc .. managers.localization:text("bm_menu_damage_type_bayonet")
		for side, dmg_type in pairs(dmg_types) do
			melee_damage_desc = melee_damage_desc .. managers.localization:text("bm_melee_dmg_"..dmg_type)
		end
		melee_damage_desc = melee_damage_desc
	end
	melee_damage_desc = melee_damage_desc .. (melee_damage_desc~="" and "\n" or "")

	local nofold = ""
	if part.stock_data
	and tweak_data.weapon[self:get_weapon_id_by_factory_id(factory_id)]
	and table.contains(tweak_data.weapon[self:get_weapon_id_by_factory_id(factory_id)].categories, "akimbo") then
		nofold = nofold .. managers.localization:text("bm_nofold_akimbo", params).."\n\n"

		stock_data = ""
	elseif part.nofold_1 then
		local params = {
			PART_TYPE = managers.localization:text("bm_menu_"..part.type),
			NOFOLD = managers.localization:text("bm_menu_"..part.nofold_1),
		}
		nofold = nofold .. managers.localization:text("bm_nofold_1", params).."\n\n"

		stock_data = ""
	elseif part.nofold_0 then
		local params = {
			PART_TYPE = managers.localization:text("bm_menu_"..part.type),
			NOFOLD = managers.localization:text("bm_menu_"..part.nofold_0),
		}
		nofold = nofold .. managers.localization:text("bm_nofold_0", params).."\n\n"

		stock_data = ""
	end



	return (
		result..stock_data..gadget_data..secondsight_data..piggyback_data..properties
		..md_code_desc
		..gadget_power_desc
		..melee_damage_desc
		..nofold
	)
end



local wep_cat_strings = {
	"menu_assault_rifle",
	"menu_snp",
	"menu_lmg",
	"menu_shotgun",
	"menu_smg",
	"menu_machine_pistol",
	"menu_akimbo_machine_pistol",
	"menu_wpn_special",
	"menu_pistol",
	"menu_akimbo_pistol",
	"menu_revolver",
	"menu_akimbo_revolver",

	"menu_rifle",
	"menu_lightmachinegun",
}
local lookup_cat = {
	assault_rifle = "menu_rifle",
	dmr = "menu_rifle",
	snp = "menu_rifle",
	lmg = "menu_lightmachinegun",
	machine_pistol = "menu_smg",
}
local delete = { "12G", "9mm", "40mm", "5.56", "7.62", ".308", ".50 cal", ".40", ".45", ".44", ".357" }

function WeaponFactoryManager:get_weapon_name_by_factory_id(factory_id)
	local upgrade = managers.upgrades:weapon_upgrade_by_factory_id(factory_id)
	if not upgrade then
		Application:error("[WeaponFactoryManager:get_weapon_name_by_factory_id] Found no upgrade for factory id", factory_id)
		return
	end

	local weapon_id = upgrade.weapon_id
	local wep_tweak = tweak_data.weapon[weapon_id]
	local wep_name = managers.localization:text(wep_tweak.name_id)
	local wep_cat = wep_tweak.categories[#wep_tweak.categories]
	local real_cat = lookup_cat[wep_cat] or ("menu_"..wep_cat)
	local real_cat_plural = real_cat.."s"

	for i, k in ipairs(wep_cat_strings) do
		local cat_loc = managers.localization:text(k)
		local cat_loc_plural = managers.localization:text(k.."s")

		local start_i, end_i = string.find(wep_name, cat_loc_plural, 1, true)
		if start_i then
			real_cat = real_cat_plural
		else
			start_i, end_i = string.find(wep_name, cat_loc, 1, true)
		end

		if start_i then
			wep_name = string.sub(wep_name, 1, start_i - 1) .. managers.localization:text(real_cat) .. string.sub(wep_name, end_i + 1)
			break
		end
	end

	for i, k in ipairs(delete) do
		local start_i, end_i = string.find(wep_name, " "..k, 1, true)

		if start_i then
			wep_name = string.sub(wep_name, 1, start_i - 1) .. string.sub(wep_name, end_i + 1)
			break
		end
	end

	return wep_name
end

function WeaponFactoryManager:get_part_name_by_part_id(part_id)
	local part_tweak_data = tweak_data.weapon.factory.parts[part_id]

	if not part_tweak_data then
		Application:error("[WeaponFactoryManager:get_part_name_by_part_id] Found no part with part id", part_id)

		return
	end

	return managers.localization:text(part_tweak_data.name_id or "")
end



--GET STATS: SUPPORT NEW STATS
function WeaponFactoryManager:get_stats(factory_id, blueprint)
	local factory = tweak_data.weapon.factory
	local forbidden = self:_get_forbidden_parts(factory_id, blueprint)
	local override = self:_get_override_parts(factory_id, blueprint)
	local stats = {}

	for _, part_id in ipairs(blueprint) do
		if not forbidden[part_id] and factory.parts[part_id].stats then
			local part = self:_part_data(part_id, factory_id, override)

			for stat_type, value in pairs(part.stats) do
				if type(value) == "number" then
					stats[stat_type] = (stats[stat_type] or 0) + value
				elseif type(value) == "string" then
					stats[stat_type] = value
				elseif type(value) == "table" then
					stats[stat_type] = stats[stat_type] or {}
					for i, k in pairs(value) do
						if type(k)~="number" then
							stats[stat_type][i] = k
						else
							stats[stat_type][i] = (stats[stat_type][i] or 0) + k
						end
					end
				end
			end
		end
	end

	return stats
end

function WeaponFactoryManager:_get_forbidden_parts(factory_id, blueprint, parent_blueprint)
	local key = nil
	if self.blueprint_to_key then
		local key = self:blueprint_to_key(factory_id, parent_blueprint or blueprint)
		local cache = self._forbidden_parts_cache[key]

		if not parent_blueprint and cache then
			return cache
		end
	end

	local factory = tweak_data.weapon.factory
	local forbidden = {}
	local override = self:_get_override_parts(factory_id, blueprint)

	for _, part_id in ipairs(blueprint) do
		if self:is_part_valid(part_id) then
			local part = self:_part_data(part_id, factory_id, override)

			if part.depends_on then
				local part_forbidden = true

				for _, other_part_id in ipairs(blueprint) do
					local other_part = self:_part_data(other_part_id, factory_id, override)

					if part.depends_on == other_part.type then
						part_forbidden = false

						break
					end
				end

				if part_forbidden then
					forbidden[part_id] = part.depends_on
				end
			end

			if part.forbids then
				for _, forbidden_id in ipairs(part.forbids) do
					forbidden[forbidden_id] = part_id
				end
			end

			if part.adds and #part.adds>0 then
				local add_forbidden = self:_get_forbidden_parts2(factory_id, part.adds, blueprint)

				for forbidden_id, part_id in pairs(add_forbidden) do
					forbidden[forbidden_id] = part_id
				end
			end
		else
			Application:error("[WeaponFactoryManager:_get_forbidden_parts] Part do not exist!", part_id, "factory_id", factory_id)

			forbidden[part_id] = part_id
		end
	end

	if key then
		self._forbidden_parts_cache[key] = forbidden
	end

	return forbidden
end
function WeaponFactoryManager:_get_forbidden_parts2(factory_id, blueprint, parent_blueprint)
	local factory = tweak_data.weapon.factory
	local forbidden = {}
	local override = self:_get_override_parts(factory_id, blueprint)

	for _, part_id in ipairs(blueprint) do
		if self:is_part_valid(part_id) then
			local part = self:_part_data(part_id, factory_id, override)

			if part.depends_on then
				local part_forbidden = true

				for _, other_part_id in ipairs(blueprint) do
					local other_part = self:_part_data(other_part_id, factory_id, override)

					if part.depends_on == other_part.type then
						part_forbidden = false

						break
					end
				end

				if part_forbidden then
					forbidden[part_id] = part.depends_on
				end
			end

			if part.forbids then
				for _, forbidden_id in ipairs(part.forbids) do
					forbidden[forbidden_id] = part_id
				end
			end

			if part.adds and #part.adds>0 then
				local add_forbidden = self:_get_forbidden_parts2(factory_id, part.adds, blueprint)

				for forbidden_id, part_id in pairs(add_forbidden) do
					forbidden[forbidden_id] = part_id
				end
			end
		else
			Application:error("[WeaponFactoryManager:_get_forbidden_parts] Part do not exist!", part_id, "factory_id", factory_id)

			forbidden[part_id] = part_id
		end
	end

	return forbidden
end
function WeaponFactoryManager:_get_forbidden_partsq(factory_id, blueprint)
	local factory = tweak_data.weapon.factory
	local forbidden = {}
	local override = {} --self:_get_override_parts(factory_id, blueprint)

	--[[for _, part_id in ipairs(blueprint) do
		if self:is_part_valid(part_id) then
			local part = self:_part_data(part_id, factory_id, override)

			if part.depends_on then
				local part_forbidden = true

				for _, other_part_id in ipairs(blueprint) do
					local other_part = self:_part_data(other_part_id, factory_id, override)

					if part.depends_on == other_part.type then
						part_forbidden = false

						break
					end
				end

				if part_forbidden then
					forbidden[part_id] = part.depends_on
				end
			end

			if part.forbids then
				for _, forbidden_id in ipairs(part.forbids) do
					forbidden[forbidden_id] = part_id
				end
			end

			if part.adds then
				local add_forbidden = self:_get_forbidden_parts(factory_id, part.adds)

				for forbidden_id, part_id in pairs(add_forbidden) do
					forbidden[forbidden_id] = part_id
				end
			end
		else
			Application:error("[WeaponFactoryManager:_get_forbidden_parts] Part do not exist!", part_id, "factory_id", factory_id)

			forbidden[part_id] = part_id
		end
	end]]

	return forbidden
end



function WeaponFactoryManager:can_add_part(factory_id, part_id, blueprint)
	local new_blueprint = deep_clone(blueprint)

	table.insert(new_blueprint, part_id)

	local forbidden = self:_get_forbidden_parts(factory_id, new_blueprint)

	for forbid_part_id, forbidder_part_id in pairs(forbidden) do
		if forbid_part_id == part_id then
			return forbidder_part_id
		end
	end

	return nil
end



function WeaponFactoryManager:_part_data(part_id, factory_id, override)
	local factory = tweak_data.weapon.factory

	if not self:is_part_valid(part_id) then
		Application:error("[WeaponFactoryManager:_part_data] Part do not exist!", part_id, "factory_id", factory_id)

		return {}
	end

	local part = deep_clone(factory.parts[part_id])

	if factory[factory_id].override and factory[factory_id].override[part_id] then
		for d, v in pairs(factory[factory_id].override[part_id]) do
			part[d] = type(v) == "table" and deep_clone(v) or v
		end
	end

	if override and override[part_id] then
		for d, v in pairs(override[part_id]) do
			part[d] = type(v) == "table" and deep_clone(v) or v
		end
	end

	return part
end



function WeaponFactoryManager:get_assembled_blueprintq(factory_id, blueprint)
	local assembled_blueprint = {}
	local factory = tweak_data.weapon.factory
	local forbidden = {} --self:_get_forbidden_parts(factory_id, blueprint)
	local override = self:_get_override_parts(factory_id, blueprint)

	for _, part_id in ipairs(blueprint) do
		--[[if not forbidden[part_id] then
			local part = self:_part_data(part_id, factory_id, override)
			local original_part = factory.parts[part_id] or part

			if factory[factory_id].adds and factory[factory_id].adds[part_id] then
				--[[local add_blueprint = self:get_assembled_blueprint(factory_id, factory[factory_id].adds[part_id]) or {}

				for i, d in ipairs(add_blueprint) do
					table.insert(assembled_blueprint, d)
				end
			end

			if part.adds_type then
				for _, add_type in ipairs(part.adds_type) do
					local add_id = factory[factory_id][add_type]

					table.insert(assembled_blueprint, add_id)
				end
			end

			if part.adds then
				for _, add_id in ipairs(part.adds) do
					table.insert(assembled_blueprint, add_id)
				end
			end

			table.insert(assembled_blueprint, part_id)
		end]]
	end

	return assembled_blueprint
end



--REMOVE STINKY Y STANCE_MOD OF SIGHTS
function WeaponFactoryManager:get_stance_mod(factory_id, blueprint, using_second_sight)
	local factory = tweak_data.weapon.factory
	local wep_factory = tweak_data.weapon.factory[factory_id]
	local assembled_blueprint = self:get_assembled_blueprint(factory_id, blueprint)
	local forbidden = self:_get_forbidden_parts(factory_id, assembled_blueprint)
	local override = self:_get_override_parts(factory_id, assembled_blueprint)
	local part = nil
	local translation = Vector3()
	local rotation = Rotation()
	local is_not_sight_type, is_weapon_sight, is_second_sight = nil
	local second_sight_id = using_second_sight

	local has_main_sight = nil
	local has_ironsight_extrable = nil
	local using_stance_mod = nil
	for _, part_id in ipairs(assembled_blueprint) do
		if not forbidden[part_id] then
			local part = self:_part_data(part_id, factory_id, override)
			has_main_sight = has_main_sight or (part.type=="sight" and not part.blank_sight and part.sub_type~="ironsight")
			has_ironsight_extrable = has_ironsight_extrable or (part.sub_type=="ironsight_extrable")
			using_stance_mod = using_stance_mod or (part.stats and part.stats.use_stance_mod)
		end
	end

	for _, part_id in ipairs(assembled_blueprint) do
		if not forbidden[part_id] then
			part = self:_part_data(part_id, factory_id, override)

			if part.stance_mod or (part.stats and (part.stats.sightheight or part.stats.sightpos)) then
				is_ironsight = part.type=="ironsight" or part.sub_type=="ironsight"

				is_not_sight_type = part.type~="sight" and part.type~="second_sight" and part.sub_type~="second_sight" or false
				is_weapon_sight = not second_sight_id and (part.type=="sight" and not part.blank_sight) or is_ironsight or false
				is_second_sight = second_sight_id and part_id==second_sight_id or false

				if (is_not_sight_type or is_weapon_sight or is_second_sight) and ((part.stance_mod and part.stance_mod[factory_id]) or (part.stats and (part.stats.sightheight or part.stats.sightpos))) then
					local part_translation = (
						(part.stats and part.stats.sightpos) and Vector3(part.stats.sightpos[1], 0, part.stats.sightpos[2])
						or ((part.stats and part.stats.sightheight) and Vector3(0, 0, -part.stats.sightheight))
					) or (part.stance_mod and part.stance_mod[factory_id] and part.stance_mod[factory_id].translation)

					local sm = part.stance_mod and part.stance_mod[factory_id] and part.stance_mod[factory_id].translation
					part_translation = (
						using_stance_mod
						and (sm and Vector3(sm.x, 0, sm.z))
						or part_translation
					)

					if part.stats and part.stats.use_stance_mod and wep_factory.sightheight_mod then
						part_translation = part_translation + Vector3(0,0,-wep_factory.sightheight_mod)
					end

					if part_translation then
						if (
							not ((is_ironsight and (has_main_sight or using_second_sight)))
							and not (part.type=="extra" and using_stance_mod)
							and not (not has_main_sight and not is_ironsight and not using_second_sight)
						) then
							--managers.mission._fading_debug_output:script().log(tostring(part_id).." "..tostring(part_translation), Color.white)
							mvector3.add(translation, part_translation)
						end
					end

					local part_rotation = part.stats and part.stats.sightpos and math.string_to_rotation(CoreMath.vector_to_string(Vector3(0, 0, part.stats.sightpos[3]==-45 and -NQR.settings.nqr_secondsightangle_value or part.stats.sightpos[3]))) or (part.stance_mod and part.stance_mod[factory_id] and part.stance_mod[factory_id].rotation)
					if part_rotation then mrotation.multiply(rotation, part_rotation) end
				end
			end
		end
	end

	return { translation = translation, rotation = rotation }
end



function WeaponFactoryManager:_add_part(p_unit, factory_id, part_id, forbidden, override, parts, third_person, need_parent, async_task_data)
	if forbidden[part_id] then
		return
	end

	local factory = tweak_data.weapon.factory
	local part = self:_part_data(part_id, factory_id, override)

	if factory[factory_id].adds and factory[factory_id].adds[part_id] then
		for _, add_id in ipairs(factory[factory_id].adds[part_id]) do
			self:_add_part(p_unit, factory_id, add_id, forbidden, override, parts, third_person, need_parent, async_task_data)
		end
	end

	if part.adds_type then
		for _, add_type in ipairs(part.adds_type) do
			local add_id = factory[factory_id][add_type]

			self:_add_part(p_unit, factory_id, add_id, forbidden, override, parts, third_person, need_parent, async_task_data)
		end
	end

	if part.adds then
		for _, add_id in ipairs(part.adds) do
			self:_add_part(p_unit, factory_id, add_id, forbidden, override, parts, third_person, need_parent, async_task_data)
		end
	end

	if parts[part_id] then
		return
	end

	local link_to_unit = p_unit

	if async_task_data then
		if part.parent then
			link_to_unit = nil
		end
	elseif part.parent then
		local parent_part = self:get_part_from_weapon_by_type(part.parent, parts)

		if parent_part then
			link_to_unit = parent_part.unit
		else
			table.insert(need_parent, part_id)

			return
		end
	end

	local unit_name = third_person and part.third_unit or part.unit
	local ids_unit_name = Idstring(unit_name)
	local package = nil

	if not third_person and not async_task_data then
		local tweak_unit_name = tweak_data:get_raw_value("weapon", "factory", "parts", part_id, "unit")
		local ids_tweak_unit_name = tweak_unit_name and Idstring(tweak_unit_name)

		if ids_tweak_unit_name and ids_tweak_unit_name == ids_unit_name then
			package = "packages/fps_weapon_parts/" .. part_id

			if DB:has(Idstring("package"), Idstring(package)) then
				self:load_package(package)
			else
				print("[WeaponFactoryManager] Expected weapon part packages for", part_id)

				package = nil
			end
		end
	end

	local flip_a_fl = part.type=="gadget" and ((part.a_fl or 0) -(factory[factory_id].a_fl or 0))
	local flip_ns = part.flip_a

	local a_obj_shift = part.a_obj_shift

	if async_task_data then
		parts[part_id] = {
			is_streaming = true,
			animations = part.animations,
			name = ids_unit_name,
			link_to_unit = link_to_unit,
			a_obj = part.a_obj and Idstring(part.a_obj),
			parent = part.parent,
			reload_objects = part.reload_objects,
			steelsight_visible = part.steelsight_visible,
			steelsight_swap_progress_trigger = part.steelsight_swap_progress_trigger,
			animation_effects = part.animation_effects,
			flip_a_fl = flip_a_fl or flip_ns,
			a_obj_shift = a_obj_shift,
		}

		managers.dyn_resource:load(ids_unit, ids_unit_name, "packages/dyn_resources", callback(self, self, "clbk_part_unit_loaded", async_task_data))
	else
		if not package then
			managers.dyn_resource:load(ids_unit, ids_unit_name, "packages/dyn_resources", false)
		end

		local unit = self:_spawn_and_link_unit(ids_unit_name, part.a_obj and Idstring(part.a_obj), third_person, link_to_unit, flip_a_fl)

		parts[part_id] = {
			unit = unit,
			animations = part.animations,
			name = ids_unit_name,
			package = package,
			reload_objects = part.reload_objects
		}

		unit:set_visible(part.steelsight_visible ~= true)

		parts[part_id].steelsight_visible = part.steelsight_visible
		parts[part_id].steelsight_swap_progress_trigger = part.steelsight_swap_progress_trigger
		parts[part_id].animation_effects = part.animation_effects
	end
end

function WeaponFactoryManager:clbk_part_unit_loaded(task_data, status, u_type, u_name)
	if not self._async_load_tasks[task_data] then
		return
	end

	if task_data.spawn then
		local function _spawn(part)
			local unit = self:_spawn_and_link_unit(part.name, part.a_obj, task_data.third_person, part.link_to_unit, part.flip_a_fl, part.a_obj_shift)

			unit:set_enabled(false)

			part.unit = unit

			part.unit:set_visible(part.link_to_unit:visible() and part.steelsight_visible ~= true)

			part.a_obj = nil
			part.link_to_unit = nil
		end

		for part_id, part in pairs(task_data.parts) do
			if part.name == u_name and part.is_streaming then
				part.is_streaming = nil

				if part.link_to_unit then
					_spawn(part)
				else
					local parent_part = self:get_part_from_weapon_by_type(part.parent, task_data.parts)

					if parent_part and parent_part.unit then
						part.link_to_unit = parent_part.unit

						_spawn(part)
					end
				end
			end
		end

		repeat
			local re_iterate = nil

			for part_id, part in pairs(task_data.parts) do
				if not part.unit and not part.is_streaming then
					local parent_part = self:get_part_from_weapon_by_type(part.parent, task_data.parts)

					if parent_part and parent_part.unit then
						part.link_to_unit = parent_part.unit

						_spawn(part)

						re_iterate = true
					end
				end
			end
		until not re_iterate
	else
		for part_id, part in pairs(task_data.parts) do
			if part.name == u_name and part.is_streaming then
				part.is_streaming = nil
			end
		end
	end

	if not task_data.all_requests_sent then
		return
	end

	for part_id, part in pairs(task_data.parts) do
		if part.is_streaming or task_data.spawn and not part.unit then
			return
		end
	end

	for part_id, part in pairs(task_data.parts) do
		if alive(part.unit) then
			part.unit:set_enabled(true)
			self:_set_visibility(part_id, part, task_data.npc, task_data.factory_id, task_data.blueprint)
		end
	end

	self._async_load_tasks[task_data] = nil

	if not task_data.done_cb then
		return
	end

	task_data.done_cb(task_data.parts, task_data.blueprint)
end

function WeaponFactoryManager:_add_parts(p_unit, factory_id, factory_weapon, blueprint, forbidden, third_person, npc, done_cb, skip_queue)
	print("[WeaponFactoryManager:_add_parts] ", p_unit, factory_id, factory_weapon, blueprint, forbidden, third_person, done_cb, skip_queue)

	self._tasks = self._tasks or {}

	local parts = {}
	local need_parent = {}
	local override = self:_get_override_parts(factory_id, blueprint)

	if self._uses_tasks and not skip_queue then
		table.insert(self._tasks, {
			blueprint_i = 1,
			need_parent_i = 1,
			done_cb = done_cb,
			p_unit = p_unit,
			factory_id = factory_id,
			blueprint = blueprint,
			forbidden = forbidden,
			third_person = third_person,
			npc = npc,
			parts = parts,
			need_parent = need_parent,
			override = override
		})
	else
		local async_task_data

		if self._uses_streaming then
			async_task_data = {
				spawn = true,
				third_person = third_person,
				npc = npc,
				parts = parts,
				done_cb = done_cb,
				blueprint = blueprint,
				factory_id = factory_id,
			}
			self._async_load_tasks = self._async_load_tasks or {}
			self._async_load_tasks[async_task_data] = true
		end

		for _, part_id in ipairs(blueprint) do
			self:_add_part(p_unit, factory_id, part_id, forbidden, override, parts, third_person, need_parent, async_task_data)
		end

		for _, part_id in ipairs(need_parent) do
			self:_add_part(p_unit, factory_id, part_id, forbidden, override, parts, third_person, need_parent, async_task_data)
		end

		if async_task_data then
			async_task_data.all_requests_sent = true

			self:clbk_part_unit_loaded(async_task_data, false, Idstring(), Idstring())
		else
			done_cb(parts, blueprint)
		end
	end

	return parts, blueprint
end

function WeaponFactoryManager:_spawn_and_link_unit(u_name, a_obj, third_person, link_to_unit, flip_a_fl, a_obj_shift)
	local unit = World:spawn_unit(u_name, Vector3(), Rotation())
	a_obj = a_obj or link_to_unit:orientation_object():name()
	local res = link_to_unit:link(a_obj, unit, unit:orientation_object():name())

	if flip_a_fl then
		--[[unit:set_rotation(unit:rotation())

		local current_rot = unit:rotation()
		local rot_90 = Rotation(0, 0, -90*flip_a_fl)
		mrotation.multiply(current_rot, rot_90) 
		unit:set_rotation(current_rot)]]
		unit:set_local_rotation(Rotation(0, 0, -90*flip_a_fl))
	end

	if a_obj_shift then
		if a_obj_shift.pos then
			unit:set_local_position(a_obj_shift.pos)
		end
		if a_obj_shift.rot then
			unit:set_local_rotation(a_obj_shift.rot)
		end
	end

	if managers.occlusion and not third_person then
		local u_key = unit:key()
		self._skip_occlusion_units[u_key] = (self._skip_occlusion_units[u_key] or 0) + 1

		managers.occlusion:remove_occlusion(unit)
	end

	return unit
end

function WeaponFactoryManager:_set_visibility(part_id, part, npc, factory_id, blueprint)
	local visibility = self:_visibility_from_part_id(part_id, factory_id, blueprint)

	if visibility then
		for _, group in ipairs(visibility) do
			if not group.condition or group:condition(part, npc) then
				for object_name, visible in pairs(group.objects) do
					local object = part.unit:get_object(Idstring(object_name))

					if object then
						object:set_visibility(visible)
					end
				end
			end
		end
	end
end

function WeaponFactoryManager:_visibility_from_part_id(part_id, factory_id, blueprint)
	local factory = tweak_data.weapon.factory

	if factory_id and blueprint then
		local override = self:_get_override_parts(factory_id, blueprint)
		local part_data = self:_part_data(part_id, factory_id, override)

		if part_data then return part_data.visibility end
	end

	return factory.parts[part_id] and factory.parts[part_id].visibility
end




function WeaponFactoryManager:_assemble(factory_id, p_unit, blueprint, third_person, npc, done_cb, skip_queue)
	if not done_cb then
		Application:error("-----------------------------")
		Application:stack_dump()
	end

	local factory = tweak_data.weapon.factory
	local factory_weapon = factory[factory_id]
	local forbidden = self:_get_forbidden_parts(factory_id, blueprint)



	return self:_add_parts(p_unit, factory_id, factory_weapon, blueprint, forbidden, third_person, npc, done_cb, skip_queue)
end