function NewRaycastWeaponBase:_assemble_completed(clbk, parts, blueprint)
	self._parts = parts
	self._blueprint = blueprint

	self:_apply_cosmetics(callback(self, self, "_cosmetics_applied", clbk))
	self:apply_texture_switches()
	self:apply_material_parameters()
	self:configure_scope()
	self:_update_fire_object()
	self:_update_stats_values()
	self:set_scope_enabled(true)
	self:_chk_has_bullet_belt()
	self:_chk_has_charms(parts)

	self._assembly_complete = true

	--managers.menu_scene:update_weapon_stock_config(self._factory_id, self.custom_configs, self._unit)
end

function NewRaycastWeaponBase:tweak_data_anim_play(anim, speed_multiplier, offsetq, dont_play, skip_sao_check)
	--managers.mission._fading_debug_output:script().log(tostring(anim).." "..tostring(speed_multiplier).." "..tostring(offsetq),  Color.white)

	local orig_anim = anim
	local unit_anim = orig_anim
	local effect_manager = World:effect_manager()
	speed_multiplier = speed_multiplier or 1
	local data = tweak_data.weapon.factory[self._factory_id]
	--local offset = (offsetq and offsetq~=0) and offsetq or self:_get_anim_start_offset(animation_data)

	if data.animations and data.animations[unit_anim] then
		local animation_data = data.animations[unit_anim]
		local anim_name = type(animation_data) == "table" and animation_data.anim or animation_data
		local ids_anim_name = Idstring(anim_name)
		local length = self._unit:anim_length(ids_anim_name)

		self._unit:anim_stop(ids_anim_name)
		if not dont_play then self._unit:anim_play_to(ids_anim_name, length, speed_multiplier) end

		--local offset = (offsetq and offsetq~=0) and offsetq or self:_get_anim_start_offset(animation_data)
		local offset = (offsetq and offsetq~=0) and offsetq
		if offset then self._unit:anim_set_time(ids_anim_name, offset) end

		if type(animation_data)=="table" then
			length = self:_get_anim_legth_modifier(animation_data, length)
			self._unit:anim_play_to(ids_anim_name, length, speed_multiplier)
		end
	end

	for part_id, data in pairs(self._parts) do
		if data.unit and data.animations and data.animations[unit_anim] then
			local animation_data = data.animations[unit_anim]
			local anim_name = type(animation_data) == "table" and animation_data.anim or animation_data
			local ids_anim_name = Idstring(anim_name)
			local length = data.unit:anim_length(ids_anim_name)

			data.unit:anim_stop(ids_anim_name)
			if not dont_play then data.unit:anim_play_to(ids_anim_name, length, speed_multiplier) end

			--local offset = (offsetq and offsetq~=0) and offsetq or self:_get_anim_start_offset(animation_data)
			local offset = (offsetq and offsetq~=0) and offsetq
			if offset then data.unit:anim_set_time(ids_anim_name, offset) end

			if type(animation_data)=="table" then
				length = self:_get_anim_legth_modifier(animation_data, length)
				data.unit:anim_play_to(ids_anim_name, length, speed_multiplier)
			end
		end
	end

	return true
end

function NewRaycastWeaponBase:weapon_tweak_data()
	return tweak_data.weapon[self._name_id] or tweak_data.weapon.amcar
end