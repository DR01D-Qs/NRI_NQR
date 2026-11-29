_G.NQR = _G.NQR or {}
NQR._path = ModPath
NQR._loc_path = ModPath .. "loc/"
NQR._settings_path = SavePath .. "NQR_Savefile.txt"



Hooks:PostHook(MenuManager, "init", "nqr_MenuManager:init", function(self, is_start_menu)
	if not (managers.menu and managers.menu._registered_menus.menu_main) then return end

	for i, k in pairs(managers.menu._registered_menus.menu_main.logic._data._nodes.main._items) do
		if k._parameters.name=="story_missions" then
			k._enabled = false
			k._parameters.help_id = "menu_wip"
			break
		end
	end
	for i, k in pairs(managers.menu._registered_menus.menu_main.logic._data._nodes.lobby._items) do
		if k._parameters.name=="story_missions" then
			k._enabled = false
			k._parameters.help_id = "menu_wip"
			break
		end
	end
end)



function MenuCrimeNetFiltersInitiator:modify_node(original_node, data)
	local node = original_node

	node:item("toggle_friends_only"):set_value(Global.game_settings.search_friends_only and "on" or "off")

	if MenuCallbackHandler:is_win32() then
		local matchmake_filters = managers.network.matchmake:lobby_filters()

		node:item("toggle_new_servers_only"):set_value(matchmake_filters.num_players and matchmake_filters.num_players.value or -1)
		node:item("toggle_server_state_lobby"):set_value(matchmake_filters.state and matchmake_filters.state.value or -1)
		node:item("toggle_job_appropriate_lobby"):set_value(Global.game_settings.search_appropriate_jobs and "on" or "off")
		node:item("toggle_allow_safehouses"):set_value(Global.game_settings.allow_search_safehouses and "on" or "off")
		node:item("toggle_mutated_lobby"):set_value(Global.game_settings.search_mutated_lobbies and "on" or "off")
		node:item("toggle_modded_lobby"):set_value(Global.game_settings.search_modded_lobbies and "on" or "off")
		node:item("toggle_one_down_lobby"):set_value(Global.game_settings.search_one_down_lobbies and "on" or "off")
		node:item("max_lobbies_filter"):set_value(managers.network.matchmake:get_lobby_return_count())
		node:item("server_filter"):set_value(managers.network.matchmake:distance_filter())
		node:item("difficulty_filter"):set_value(matchmake_filters.difficulty and matchmake_filters.difficulty.value or -1)
		node:item("job_plan_filter"):set_value(matchmake_filters.job_plan and matchmake_filters.job_plan.value or -1)
		node:item("gamemode_filter"):set_value(Global.game_settings.gamemode_filter or GamemodeStandard.id)
		node:item("max_spree_difference_filter"):set_value(Global.game_settings.crime_spree_max_lobby_diff or -1)
		node:item("skirmish_wave_filter"):set_value(Global.game_settings.skirmish_wave_filter or 99)

		local job_id_filter = node:item("job_id_filter")

		if job_id_filter then
			job_id_filter:set_value(managers.network.matchmake:get_lobby_filter("job_id") or -1)
			managers.network.matchmake:add_lobby_filter("job_id", job_id_filter:value(), "equal")
			managers.user:set_setting("crimenet_filter_contract", job_id_filter:value())
		end

		local kick_option_filter = node:item("kick_option_filter")

		if kick_option_filter then
			kick_option_filter:set_value(managers.network.matchmake:get_lobby_filter("kick_option") or -1)
		end

		self:add_filters(node)
	elseif MenuCallbackHandler:is_xb1() then
		node:item("difficulty_filter"):set_value(managers.network.matchmake:difficulty_filter() and "on" or "off")
		node:item("toggle_mutated_lobby"):set_value(Global.game_settings.search_mutated_lobbies and "on" or "off")
		node:item("toggle_crimespree_lobby"):set_value(Global.game_settings.search_crimespree_lobbies and "on" or "off")
		node:item("max_spree_difference_filter"):set_value(Global.game_settings.crime_spree_max_lobby_diff or -1)
	end

	self:update_node(node)

	if data and data.back_callback then
		table.insert(node:parameters().back_callback, data.back_callback)
	end

	node:parameters().menu_component_data = data

	local nodee = node:item("difficulty_filter")
	if nodee then
		if nodee._all_options then
			nodee._all_options[6] = nil
			nodee._all_options[2]._parameters.text_id = "menu_difficulty_easy"
			nodee._all_options[3]._parameters.text_id = "menu_difficulty_normal"
			nodee._all_options[4]._parameters.text_id = "menu_difficulty_hard"
		end
		if nodee._options then
			nodee._options[6] = nil
			nodee._options[2]._parameters.text_id = "menu_difficulty_easy"
			nodee._options[3]._parameters.text_id = "menu_difficulty_normal"
			nodee._options[4]._parameters.text_id = "menu_difficulty_hard"
		end
	end

	return node
end
function MenuQuickplaySettingsInitiator:modify_node(node)
	local stealth_item = node:item("quickplay_settings_stealth")
	local loud_item = node:item("quickplay_settings_loud")
	local stealth_on = managers.user:get_setting("quickplay_stealth")
	local loud_on = managers.user:get_setting("quickplay_loud")

	stealth_item:set_value(stealth_on and "on" or "off")
	loud_item:set_value(loud_on and "on" or "off")
	stealth_item:set_parameter("loud", loud_item)
	loud_item:set_parameter("stealth", stealth_item)
	node:item("quickplay_settings_level_min"):set_max(tweak_data.quickplay.max_level_diff[1])
	node:item("quickplay_settings_level_min"):set_value(Global.crimenet and Global.crimenet.quickplay and Global.crimenet.quickplay.level_diff_min or tweak_data.quickplay.default_level_diff[1])
	node:item("quickplay_settings_level_max"):set_max(tweak_data.quickplay.max_level_diff[2])
	node:item("quickplay_settings_level_max"):set_value(Global.crimenet and Global.crimenet.quickplay and Global.crimenet.quickplay.level_diff_max or tweak_data.quickplay.default_level_diff[2])

	local mutators_item = node:item("quickplay_settings_mutators")
	local mutators_on = managers.user:get_setting("quickplay_mutators")

	mutators_item:set_value(mutators_on and "on" or "off")

	local difficulty_item = node:item("quickplay_settings_difficulty")

	if not difficulty_item then
		local options = {
			{
				value = "any",
				text_id = "menu_any",
				_meta = "option"
			}
		}

		for _, difficulty in ipairs(tweak_data.difficulties) do
			if difficulty ~= "easy" then
				table.insert(options, {
					_meta = "option",
					text_id = tweak_data.difficulty_name_ids[difficulty],
					value = difficulty
				})
			end
		end

		difficulty_item = self:create_multichoice(node, options, {
			callback = "quickplay_difficulty",
			name = "quickplay_settings_difficulty",
			help_id = "menu_quickplay_settings_difficulty",
			text_id = "menu_quickplay_settings_difficulty"
		}, 1)
	end

	if Global.crimenet and Global.crimenet.quickplay and Global.crimenet.quickplay.difficulty then
		difficulty_item:set_value(Global.crimenet.quickplay.difficulty)
	else
		difficulty_item:set_value("any")
	end

	local nodee = difficulty_item
	if nodee then
		if nodee._all_options then
			nodee._all_options[6] = nil
			nodee._all_options[2]._parameters.text_id = "menu_difficulty_easy"
			nodee._all_options[3]._parameters.text_id = "menu_difficulty_normal"
			nodee._all_options[4]._parameters.text_id = "menu_difficulty_hard"
		end
		if nodee._options then
			nodee._options[6] = nil
			nodee._options[2]._parameters.text_id = "menu_difficulty_easy"
			nodee._options[3]._parameters.text_id = "menu_difficulty_normal"
			nodee._options[4]._parameters.text_id = "menu_difficulty_hard"
		end
	end

	return node
end
function MenuCrimeNetContactChillInitiator:modify_node(original_node, data)
	local node = original_node

	node:clean_items()

	local params = {
		callback = "_on_chill_change_difficulty",
		name = "difficulty",
		text_id = "menu_lobby_difficulty_title",
		help_id = "menu_diff_help",
		filter = true
	}
	local data_node = {
		{
			value = "normal",
			text_id = "menu_difficulty_easy",
			_meta = "option"
		},
		{
			value = "hard",
			text_id = "menu_difficulty_normal",
			_meta = "option"
		},
		{
			value = "overkill",
			text_id = "menu_difficulty_hard",
			_meta = "option"
		},
		{
			value = "overkill_145",
			text_id = "menu_difficulty_overkill",
			_meta = "option"
		},
		type = "MenuItemMultiChoice"
	}
	local new_item = node:create_item(data_node, params)

	new_item:set_enabled(true)
	node:add_item(new_item)

	params = {
		callback = "_on_chill_change_one_down",
		name = "toggle_one_down",
		text_id = "menu_toggle_one_down"
	}
	data_node = {
		{
			w = "24",
			y = "0",
			h = "24",
			s_y = "24",
			value = "on",
			s_w = "24",
			s_h = "24",
			s_x = "24",
			_meta = "option",
			icon = "guis/textures/menu_tickbox",
			x = "24",
			s_icon = "guis/textures/menu_tickbox"
		},
		{
			w = "24",
			y = "0",
			h = "24",
			s_y = "24",
			value = "off",
			s_w = "24",
			s_h = "24",
			s_x = "0",
			_meta = "option",
			icon = "guis/textures/menu_tickbox",
			x = "0",
			s_icon = "guis/textures/menu_tickbox"
		},
		type = "CoreMenuItemToggle.ItemToggle"
	}
	new_item = node:create_item(data_node, params)

	new_item:set_value("off")
	new_item:set_enabled(true)
	node:add_item(new_item)

	params = {
		callback = "play_chill_combat",
		name = "CustomSafeHouseDefendBtn",
		align = "left",
		text_id = "menu_cn_chill_combat_defend"
	}
	data_node = {}
	new_item = node:create_item(data_node, params)

	new_item:set_enabled(true)
	node:add_item(new_item)

	params = {
		callback = "ignore_chill_combat",
		name = "CustomSafeHouseIgnoreBtn",
		align = "left",
		text_id = "menu_cn_chill_combat_ignore_defend"
	}
	data_node = {}
	new_item = node:create_item(data_node, params)

	new_item:set_enabled(true)
	node:add_item(new_item)

	params = {
		visible_callback = "is_pc_controller",
		name = "back",
		last_item = "true",
		text_id = "menu_back",
		align = "left",
		previous_node = "true"
	}
	data_node = {}
	new_item = node:create_item(data_node, params)

	node:add_item(new_item)
	node:set_default_item_name(self.DEFAULT_ITEM)
	node:select_item(self.DEFAULT_ITEM)

	return node
end

--SET SENSITIVITY: FIX FOV BASED SENS
local temp_vec1 = Vector3()
function MenuManager:set_mouse_sensitivity(zoomed)
	local zoom_sense = zoomed
	local sense_x, sense_y = nil

	if zoom_sense then
		sense_x = managers.user:get_setting("camera_zoom_sensitivity_x")
		sense_y = managers.user:get_setting("camera_zoom_sensitivity_y")
	else
		sense_x = managers.user:get_setting("camera_sensitivity_x")
		sense_y = managers.user:get_setting("camera_sensitivity_y")
	end

	if zoomed and managers.user:get_setting("enable_fov_based_sensitivity") and alive(managers.player:player_unit()) then
		local state = managers.player:player_unit():movement():current_state()

		if alive(state._equipped_unit) then
			local fov = managers.user:get_setting("fov_multiplier")
			local scale = math.max(state._equipped_unit:base():zoom() or 1, 1.1)
			sense_x = sense_x / scale
			sense_y = sense_y / scale
		end
	end

	local multiplier = temp_vec1

	mvector3.set_static(multiplier, sense_x * self._look_multiplier.x, sense_y * self._look_multiplier.y, 0)
	self._controller:get_setup():get_connection("look"):set_multiplier(multiplier)
	managers.controller:request_rebind_connections()
end



--SWAP THE STRING FOR BUYING A WEP PART
function MenuManager:show_confirm_blackmarket_weapon_mod_purchase(params)
	local dialog_data = {
		title = managers.localization:text("dialog_bm_crafted_sell_title"),
		text = managers.localization:text("dialog_bm_purchase_mod", {
			slot = params.slot,
			item = params.name
		}) .. "\n\n" .. managers.localization:text("dialog_bm_purchase_coins_nqr", {
			money = params.money
		}),
		focus_button = 2
	}
	local yes_button = {
		text = managers.localization:text("dialog_yes"),
		callback_func = params.yes_func
	}
	local no_button = {
		text = managers.localization:text("dialog_no"),
		callback_func = params.no_func,
		cancel_button = true
	}
	dialog_data.button_list = {
		yes_button,
		no_button
	}

	managers.system_menu:show(dialog_data)
end

--REMOVE STRING WITH PART COST
function MenuManager:show_confirm_blackmarket_mod(params)
	local l_local = managers.localization
	local dialog_data = {
		focus_button = 2,
		title = l_local:text("dialog_bm_weapon_modify_title"),
		text = l_local:text("dialog_blackmarket_slot_item", {
			slot = params.slot,
			item = params.weapon_name
		}) .. "\n\n" .. l_local:text("dialog_blackmarket_mod_" .. (params.add and "add" or "remove"), {
			mod = params.name
		}) .. "\n"
	}
	local warn_lost_mods = false

	if params.add and params.replaces and #params.replaces > 0 then
		dialog_data.text = dialog_data.text .. l_local:text("dialog_blackmarket_mod_replace", {
			mod = managers.weapon_factory:get_part_name_by_part_id(params.replaces[1])
		}) .. "\n"
		warn_lost_mods = true
	end

	if params.removes and #params.removes > 0 then
		local mods = ""

		for _, mod_name in ipairs(params.removes) do
			if Application:production_build() and managers.weapon_factory:is_part_standard_issue(params.factory_id, mod_name) then
				Application:error("[MenuManager:show_confirm_blackmarket_mod] Standard Issuse Part Detected!", inspect(params))
			end

			mods = mods .. "\n" .. managers.weapon_factory:get_part_name_by_part_id(mod_name)
		end

		dialog_data.text = dialog_data.text .. "\n" .. l_local:text("dialog_blackmarket_mod_conflict", {
			mods = mods
		}) .. "\n"
		warn_lost_mods = true
	end

	if not params.ignore_lost_mods and (warn_lost_mods or not params.add) then
		dialog_data.text = dialog_data.text .. "\n" .. l_local:text("dialog_blackmarket_lost_mods_warning")
	end

	--[[if params.add and params.money then
		dialog_data.text = dialog_data.text .. "\n" .. l_local:text("dialog_blackmarket_mod_cost", {
			money = params.money
		})
	end]]

	local yes_button = {
		text = managers.localization:text("dialog_yes"),
		callback_func = params.yes_func
	}
	local no_button = {
		text = managers.localization:text("dialog_no"),
		callback_func = params.no_func,
		cancel_button = true
	}
	dialog_data.button_list = {
		yes_button,
		no_button
	}

	managers.system_menu:show(dialog_data)
end

MenuCustomizeGadgetInitiator = MenuCustomizeGadgetInitiator or class(MenuCrimeNetSpecialInitiator)
local padding = 10
function MenuNodeCustomizeGadgetGui:_setup_item_panel(safe_rect, res)
	MenuNodeCustomizeGadgetGui.super._setup_item_panel(self, safe_rect, res)
	self.item_panel:set_w(safe_rect.width * (1 - self._align_line_proportions))
	self.item_panel:set_center(self.item_panel:parent():w() / 2, self.item_panel:parent():h() / 2)

	local static_y = self.static_y and safe_rect.height * self.static_y

	if static_y and static_y < self.item_panel:y() then
		self.item_panel:set_y(static_y)
	end

	self.item_panel:set_position(math.round(self.item_panel:x()), math.round(self.item_panel:y()))
	self:_rec_round_object(self.item_panel)

	if alive(self.box_panel) then
		self.item_panel:parent():remove(self.box_panel)

		self.box_panel = nil
	end

	self.box_panel = self.item_panel:parent():panel()

	self.box_panel:set_x(self.item_panel:x())
	self.box_panel:set_w(self.item_panel:w())

	if self._align_data.panel:h() < self.item_panel:h() then
		self.box_panel:set_y(0)
		self.box_panel:set_h(self.item_panel:parent():h())
	else
		self.box_panel:set_y(self.item_panel:top())
		self.box_panel:set_h(self.item_panel:h())
	end

	self.box_panel:grow(20, 20)
	self.box_panel:move(-10, -10)
	self.box_panel:set_layer(151)

	local data = self.node:parameters().menu_component_data
	local slot = data.slot
	local category = data.category
	local part_id = data.name
	local wep_crafted = managers.blackmarket:get_crafted_category_slot(category, slot)
	local wep_id = wep_crafted.weapon_id
	local wep_tweak = tweak_data.weapon[wep_id]
	local mod_td = tweak_data.weapon.factory.parts[part_id]
	local mod_td = managers.weapon_factory:get_part_data_by_part_id_from_weapon(part_id, wep_crafted.factory_id, wep_crafted.blueprint)

	if mod_td.type=="gadget" then
		local show_laser = mod_td.sub_type == "laser"
		local show_flashlight = mod_td.sub_type == "flashlight"

		if mod_td.adds then
			for _, part_id in ipairs(mod_td.adds) do
				local sub_type = tweak_data.weapon.factory.parts[part_id].sub_type
				show_laser = sub_type == "laser" or show_laser
				show_flashlight = sub_type == "flashlight" or show_flashlight
			end
		end

		local next_panel_h = padding + 2 + (tweak_data.menu.pd2_small_font_size + 1) * 3

		if show_flashlight then
			self._flashlight_panel = self.box_panel:panel({
				h = 32,
				layer = 10,
				x = padding,
				y = next_panel_h,
				w = self.box_panel:w() - padding * 2
			})

			self:_rec_round_object(self._flashlight_panel)

			self._flashlight_color = self._flashlight_panel:rect({
				alpha = 0.8,
				blend_mode = "add",
				color = Color.red
			})
			next_panel_h = padding + 2 + (tweak_data.menu.pd2_small_font_size + 1) * 6 + 64
		end

		if show_laser then
			self._laser_panel = self.box_panel:panel({
				h = 32,
				layer = 10,
				x = padding,
				y = next_panel_h,
				w = self.box_panel:w() - padding * 2
			})

			self:_rec_round_object(self._laser_panel)

			self._laser_color = self._laser_panel:rect({
				alpha = 0.8,
				blend_mode = "add",
				color = Color.blue
			})
		end
	elseif mod_td.stock_data then
		local is_akimbo = table.contains(wep_tweak.categories, "akimbo")
		local show_fold = not is_akimbo and (mod_td.stock_data.move or mod_td.stock_data.objects)
		local show_length = mod_td.stock_data.length
		local show_height = mod_td.stock_data.height
		local show_cheek = mod_td.stock_data.cheek

		local next_panel_h = padding + 2 + (tweak_data.menu.pd2_small_font_size + 1) * 3

		if show_fold then
			self._flashlight_panel = self.box_panel:panel({
				h = 32,
				layer = 10,
				x = padding,
				y = next_panel_h,
				w = self.box_panel:w() - padding * 2
			})
			self:_rec_round_object(self._flashlight_panel)

			self._flashlight_color = self._flashlight_panel:rect({
				alpha = 0,
				blend_mode = "add",
				color = Color.red
			})
			next_panel_h = padding + 2 + (tweak_data.menu.pd2_small_font_size + 1) * 6 + 64
		end

		if show_length then
			self._laser_panel = self.box_panel:panel({
				h = 32,
				layer = 10,
				x = padding,
				y = next_panel_h,
				w = self.box_panel:w() - padding * 2
			})
			self:_rec_round_object(self._laser_panel)

			self._laser_color = self._laser_panel:rect({
				alpha = 0,
				blend_mode = "add",
				color = Color.blue
			})
			next_panel_h = padding + 2 + (tweak_data.menu.pd2_small_font_size + 1) * 6 + 64
		end

		if show_height then
			self._height_panel = self.box_panel:panel({
				h = 32,
				layer = 10,
				x = padding,
				y = next_panel_h,
				w = self.box_panel:w() - padding * 2
			})
			self:_rec_round_object(self._height_panel)

			self._height_color = self._height_panel:rect({
				alpha = 0,
				blend_mode = "add",
				color = Color.blue
			})
			next_panel_h = padding + 2 + (tweak_data.menu.pd2_small_font_size + 1) * 6 + 64
		end

		if show_cheek then
			self._cheek_panel = self.box_panel:panel({
				h = 32,
				layer = 10,
				x = padding,
				y = next_panel_h,
				w = self.box_panel:w() - padding * 2
			})
			self:_rec_round_object(self._cheek_panel)

			self._cheek_color = self._cheek_panel:rect({
				alpha = 0,
				blend_mode = "add",
				color = Color.blue
			})
		end
	end

	self:update_node_colors()

	self.boxgui = BoxGuiObject:new(self.box_panel, {
		sides = {
			1,
			1,
			1,
			1
		}
	})

	self.boxgui:set_clipping(false)
	self.boxgui:set_layer(1000)
	self.box_panel:rect({
		rotation = 360,
		color = tweak_data.screen_colors.dark_bg
	})
	self._align_data.panel:set_left(self.box_panel:left())
	self._list_arrows.up:set_world_left(self._align_data.panel:world_left())
	self._list_arrows.up:set_world_top(self._align_data.panel:world_top() - 10)
	self._list_arrows.up:set_width(self.box_panel:width())
	self._list_arrows.up:set_rotation(360)
	self._list_arrows.up:set_layer(1050)
	self._list_arrows.down:set_world_left(self._align_data.panel:world_left())
	self._list_arrows.down:set_world_bottom(self._align_data.panel:world_bottom() + 10)
	self._list_arrows.down:set_width(self.box_panel:width())
	self._list_arrows.down:set_rotation(360)
	self._list_arrows.down:set_layer(1050)
	self:_set_topic_position()
end

function MenuCustomizeGadgetInitiator:create_choice(node, params)
	local data_node = {
		type = "MenuItemMultiChoice",
	}
	if type(params.options)=="table" then
		for i, k in pairs(params.options) do
			table.insert(data_node, k)
		end
	else
		for i=1+(params.start_step or 0), params.options+(params.start_step or 0) do
			table.insert(data_node, {
				_meta = "option",
				text_id = i,
				localize = false,
				value = tonumber(string.format("%.1f", i*params.mul+params.offset)),
			})
		end
	end
	local new_item = node:create_item(data_node, params)

	node:add_item(new_item)

	if params.default_value ~= nil then
		new_item:set_value(params.default_value)
	end

	return new_item
end

function MenuCustomizeGadgetInitiator:setup_node(node, data)
	log("setup_node")
	node:clean_items()

	data = data or node:parameters().menu_component_data
	local slot = data.slot
	local category = data.category
	local part_id = data.name
	local wep_crafted = managers.blackmarket:get_crafted_category_slot(category, slot)
	local wep_id = wep_crafted.weapon_id
	local wep_tweak = tweak_data.weapon[wep_id]
	local wep_selectindex = wep_tweak and wep_tweak.use_data.selection_index
	local mod_td = tweak_data.weapon.factory.parts[part_id]
	local mod_td = managers.weapon_factory:get_part_data_by_part_id_from_weapon(part_id, wep_crafted.factory_id, wep_crafted.blueprint)

	if mod_td.type=="gadget" then
		local show_laser = mod_td.sub_type == "laser"
		local show_flashlight = mod_td.sub_type == "flashlight"

		if mod_td.adds then
			for _, part_id in ipairs(mod_td.adds) do
				local sub_type = tweak_data.weapon.factory.parts[part_id].sub_type
				show_laser = sub_type == "laser" or show_laser
				show_flashlight = sub_type == "flashlight" or show_flashlight
			end
		end

		local colors = managers.blackmarket:get_part_custom_colors(data.category, data.slot, data.name)
		local gadget_power = mod_td and mod_td.stats and mod_td.stats.gadget_power and mod_td.stats.gadget_power

		if not node:item("divider_end") then
			if show_flashlight then
				self:create_slider(node, {
					max = 360,
					name = "flashlight_hue",
					min = 0,
					callback = "set_gadget_flashlight_hue",
					step = 5,
					text_id = "bm_menu_flashlight_hue",
					show_value = true,
				})
				self:create_slider(node, {
					min = 0,
					name = "flashlight_sat",
					max = 1,
					callback = "set_gadget_flashlight_sat",
					step = 0.02,
					text_id = "bm_menu_flashlight_sat",
					default_value = 1,
					show_value = true,
				})
				--[[self:create_slider(node, {
					min = 0,
					name = "flashlight_val",
					max = 1,
					callback = "set_gadget_flashlight_val",
					step = 0.02,
					text_id = "bm_menu_flashlight_val",
					default_value = 1,
					show_value = true,
				})]]
				local mul = 0.4
				local offset = 0.2
				self:create_choice(node, {
					name = "flashlight_val",
					options = gadget_power.flashlight or 1,
					callback = "set_gadget_flashlight_val",
					text_id = "bm_gadget_power_flashlight",
					mul = mul,
					offset = offset,
					default_value = tonumber(string.format("%.1f", (gadget_power.flashlight or 1)*mul+offset)), --gotta do it this stupid way cuz of the float-point precision bs
				})

				self:create_divider(node, "flashlight_divider", nil, 64)
			end

			if show_laser then
				self:create_slider(node, {
					max = 360,
					name = "laser_hue",
					min = 0,
					callback = "set_gadget_laser_hue",
					step = 5,
					text_id = "bm_menu_laser_hue",
					show_value = true
				})
				self:create_slider(node, {
					min = 0,
					name = "laser_sat",
					max = 1,
					callback = "set_gadget_laser_sat",
					step = 0,
					text_id = "bm_menu_laser_sat",
					default_value = 1,
					show_value = true
				})
				--[[self:create_slider(node, {
					name = "laser_val",
					max = gadget_power.laser or 0.5, --1
					callback = "set_gadget_laser_val",
					step = 0.25, --0.02
					text_id = "bm_menu_laser_val",
					default_value = 1,
					show_value = true,
					min = gadget_power.laser==1 and 0 or 0.5, --tweak_data.custom_colors.defaults.laser_alpha
				})]]
				local mul = 0.3
				local offset = 0
				self:create_choice(node, {
					name = "laser_val",
					options = gadget_power.laser or 1,
					callback = "set_gadget_laser_val",
					text_id = "bm_gadget_power_laser",
					mul = mul,
					offset = offset,
					default_value = tonumber(string.format("%.1f", (gadget_power.laser or 1)*mul+offset)), --gotta do it this stupid way cuz of the float-point precision bs
				})

				self:create_divider(node, "laser_divider", nil, 64)
			end
		end

		local enabled = false
		local params = {
			callback = "set_gadget_customize_params",
			name = "confirm",
			text_id = "dialog_apply",
			align = "right",
			enabled = enabled,
			disabled_color = tweak_data.screen_colors.important_1
		}
		local data_node = {}
		local new_item = node:create_item(data_node, params)

		node:add_item(new_item)

		local params = {
			last_item = "true",
			name = "back",
			text_id = "dialog_cancel",
			align = "right",
			previous_node = "true"
		}
		local data_node = {}
		local new_item = node:create_item(data_node, params)

		node:add_item(new_item)

		if show_flashlight then
			node:set_default_item_name("flashlight_hue")
			node:select_item("flashlight_hue")
		elseif show_laser then
			node:set_default_item_name("laser_hue")
			node:select_item("laser_hue")
		end

		node:parameters().menu_component_data = data
		node:parameters().set_blackmarket_enabled = false
		local l_hue = node:item("laser_hue")
		local l_sat = node:item("laser_sat")
		local l_val = node:item("laser_val")
		local f_hue = node:item("flashlight_hue")
		local f_sat = node:item("flashlight_sat")
		local f_val = node:item("flashlight_val")
		local part_id = data.name

		if colors and colors.laser and l_hue and l_sat and l_val then
			local h, s, v = rgb_to_hsv(colors.laser.r, colors.laser.g, colors.laser.b)
			v = math.floor(v * 100 + 0.5) * 0.01

			l_hue:set_value(h)
			l_sat:set_value(s)
			l_val:set_value(v)

			l_sat._enabled = false
			if gadget_power.laser==1 then l_val._enabled = false end
		end

		if colors and colors.flashlight and f_hue and f_sat and f_val then
			local h, s, v = rgb_to_hsv(colors.flashlight.r, colors.flashlight.g, colors.flashlight.b)
			v = math.floor(v * 100 + 0.5) * 0.01

			f_hue:set_value(h)
			f_sat:set_value(s)
			f_val:set_value(v)

			if gadget_power.flashlight==1 then f_val._enabled = false end
		end

		return node
	elseif mod_td.stock_data then
		local is_akimbo = table.contains(wep_tweak.categories, "akimbo")
		local show_fold = not is_akimbo and (mod_td.stock_data.move or mod_td.stock_data.objects)
		local show_length = mod_td.stock_data.length
		local show_height = mod_td.stock_data.height
		local show_cheek = mod_td.stock_data.cheek

		local config = managers.blackmarket:get_part_custom_config(data.category, data.slot, data.name)
		--data._initial_config = deep_clone(config)

		if not node:item("divider_end") then
			if show_fold then
				self:create_choice(node, {
					name = "flashlight_val",
					options = {
						{ _meta = "option", value = 1, text_id = "bm_stock_folded" },
						{ _meta = "option", value = 0, text_id = "bm_stock_unfolded" },
					},
					callback = "set_gadget_flashlight_val",
					text_id = "bm_stock_fold",
					mul = 1,
					offset = 0,
					default_value = 2-wep_selectindex,
					start_step = -1,
				})

				self:create_divider(node, "flashlight_divider", wep_selectindex==1 and "bm_wp_stock_unfold_preview_desc" or nil, 16)
				self:create_divider(node, "flashlight_divider", nil, 8)
			end

			
			if is_akimbo then
				self:create_divider(node, "flashlight_divider", "bm_nofold_akimbo", 16)
				self:create_divider(node, "flashlight_divider", nil, 16)
			elseif mod_td.nofold_1 then
				self:create_divider(node, "flashlight_divider", "bm_nofold", 16)
				self:create_divider(node, "flashlight_divider", nil, 16)
			end

			if show_length then
				self:create_choice(node, {
					name = "laser_val",
					options = mod_td.stock_data.length.steps or 2,
					callback = "set_gadget_laser_val",
					text_id = mod_td.stats.adjustable and "bm_stock_length" or "bm_stock_addon_length",
					mul = 1,
					offset = 0,
					default_value = 0,
					start_step = -1,
				})

				self:create_divider(node, "laser_divider", nil, 24)
			end

			if show_height then
				self:create_choice(node, {
					name = "height_val",
					options = mod_td.stock_data.height.steps or 2,
					callback = "set_gadget_height_val",
					text_id = "bm_stock_height",
					mul = 1,
					offset = 0,
					default_value = 0,
					start_step = -1,
				})

				self:create_divider(node, "laser_divider", nil, 24)
			end

			if show_cheek then
				self:create_choice(node, {
					name = "cheek_val",
					options = mod_td.stock_data.cheek.steps or 2,
					callback = "set_gadget_cheek_val",
					text_id = "bm_stock_cheek",
					mul = 1,
					offset = 0,
					default_value = 0,
					start_step = -1,
				})

				self:create_divider(node, "laser_divider", nil, 24)
			end
		end

		local enabled = false
		local params = {
			callback = "set_stock_customize_params",
			name = "confirm",
			text_id = "menu_dist_filter_close",
			align = "right",
			enabled = enabled,
			disabled_color = tweak_data.screen_colors.important_1
		}
		local data_node = {}
		local new_item = node:create_item(data_node, params)
		node:add_item(new_item)

		--[[local params = {
			last_item = "true",
			name = "back",
			text_id = "dialog_cancel",
			align = "right",
			previous_node = "true"
		}
		local data_node = {}
		local new_item = node:create_item(data_node, params)
		node:add_item(new_item)]]

		if show_fold then
			node:set_default_item_name("flashlight_val")
			node:select_item("flashlight_val")
		elseif show_length then
			node:set_default_item_name("laser_val")
			node:select_item("laser_val")
		elseif show_height then
			node:set_default_item_name("height_val")
			node:select_item("height_val")
		elseif show_cheek then
			node:set_default_item_name("cheek_val")
			node:select_item("cheek_val")
		end

		node:parameters().menu_component_data = data
		node:parameters().set_blackmarket_enabled = false
		local f_hue = node:item("flashlight_hue")
		local f_sat = node:item("flashlight_sat")
		local f_val = node:item("flashlight_val")
		local l_hue = node:item("laser_hue")
		local l_sat = node:item("laser_sat")
		local l_val = node:item("laser_val")
		local h_hue = node:item("height_hue")
		local h_sat = node:item("height_sat")
		local h_val = node:item("height_val")
		local c_hue = node:item("cheek_hue")
		local c_sat = node:item("cheek_sat")
		local c_val = node:item("cheek_val")
		local part_id = data.name

		if config and config.fold and f_val then
			if f_hue then f_hue._enabled = false end
			if f_sat then f_sat._enabled = false end
			f_val:set_value(config.fold)
		end
		if config and config.length and l_val then
			if l_hue then l_hue._enabled = false end
			if l_sat then l_sat._enabled = false end
			l_val:set_value(config.length)
		end
		if config and config.height and h_val then
			if h_hue then h_hue._enabled = false end
			if h_sat then h_sat._enabled = false end
			h_val:set_value(config.height)
		end
		if config and config.cheek and c_val then
			if c_hue then c_hue._enabled = false end
			if c_sat then c_sat._enabled = false end
			c_val:set_value(config.cheek)
		end

		return node
	end
end

function MenuCallbackHandler:set_gadget_height_val()
	self:update_gadget_customization()
end
function MenuCallbackHandler:set_gadget_cheek_val()
	self:update_gadget_customization()
end

function MenuCallbackHandler:set_gadget_customize_params()
	if not managers.menu:active_menu() then
		return false
	end

	if not managers.menu:active_menu().logic then
		return false
	end

	if not managers.menu:active_menu().logic:selected_node() then
		return false
	end

	local node = managers.menu:active_menu().logic:selected_node()
	local data = node:parameters().menu_component_data
	local part_id = data.name
	local slot = data.slot
	local category = data.category
	local colors = {}
	local active_node_gui = managers.menu:active_menu().renderer:active_node_gui()

	if active_node_gui and active_node_gui.update_node_colors then
		colors = active_node_gui:update_node_colors()
	end

	managers.blackmarket:set_part_custom_colors(category, slot, part_id, colors)
	managers.menu:back()
end
function MenuCallbackHandler:set_stock_customize_params()
	log("set_stock_customize_params")
	if not managers.menu:active_menu() then
		return false
	end

	if not managers.menu:active_menu().logic then
		return false
	end

	if not managers.menu:active_menu().logic:selected_node() then
		return false
	end

	local node = managers.menu:active_menu().logic:selected_node()
	local data = node:parameters().menu_component_data
	local part_id = data.name
	local slot = data.slot
	local category = data.category
	local config = {}

	local active_node_gui = managers.menu:active_menu().renderer:active_node_gui()
	if active_node_gui and active_node_gui.update_node_colors then
		config = active_node_gui:update_node_colors(nil, true)
	end

	--managers.blackmarket:set_part_custom_config(category, slot, part_id, config)
	managers.menu:back()
end

function MenuNodeCustomizeGadgetGui:setup(node)
	log("setup")
	local l_hue = node:item("laser_hue")
	local l_sat = node:item("laser_sat")
	local l_val = node:item("laser_val")
	local f_hue = node:item("flashlight_hue")
	local f_sat = node:item("flashlight_sat")
	local f_val = node:item("flashlight_val")
	local h_hue = node:item("height_hue")
	local h_sat = node:item("height_sat")
	local h_val = node:item("height_val")
	local data = node:parameters().menu_component_data
	local slot = data.slot
	local category = data.category
	local wep_crafted = managers.blackmarket:get_crafted_category_slot(category, slot)
	local part_id = data.name
	local mod_td = tweak_data.weapon.factory.parts[part_id]
	local mod_td = managers.weapon_factory:get_part_data_by_part_id_from_weapon(part_id, wep_crafted.factory_id, wep_crafted.blueprint)

	if mod_td.type=="gadget" then
		local colors = managers.blackmarket:get_part_custom_colors(data.category, data.slot, data.name)

		if colors.laser and l_hue and l_sat and l_val then
			local h, s, v = rgb_to_hsv(colors.laser.r, colors.laser.g, colors.laser.b)

			l_hue:set_value(h)
			l_sat:set_value(s)
			l_val:set_value(v)
		end

		if colors.flashlight and f_hue and f_sat and f_val then
			local h, s, v = rgb_to_hsv(colors.flashlight.r, colors.flashlight.g, colors.flashlight.b)

			f_hue:set_value(h)
			f_sat:set_value(s)
			f_val:set_value(v)
		end

		self:update_node_colors()
	elseif mod_td.stock_data then
		local config = managers.blackmarket:get_part_custom_config(data.category, data.slot, data.name)

		if config.fold and f_val then
			f_val:set_value(config.fold)
		end
		if config.length and l_val then
			l_val:set_value(config.length)
		end
		if config.height and h_val then
			h_val:set_value(config.height)
		end
		if config.cheek and c_val then
			c_val:set_value(config.cheek)
		end

		self:update_node_colors()
	end
end

function MenuNodeCustomizeGadgetGui:update_node_colors(node)
	log("update_node_colors")
	node = node or self.node
	if not node then return end

	local data = node:parameters().menu_component_data
	local slot = data.slot
	local category = data.category
	local wep_crafted = managers.blackmarket:get_crafted_category_slot(category, slot)
	local part_id = data.name
	local mod_td = tweak_data.weapon.factory.parts[part_id]
	local mod_td = managers.weapon_factory:get_part_data_by_part_id_from_weapon(part_id, wep_crafted.factory_id, wep_crafted.blueprint)

	if mod_td.type=="gadget" then
		local colors = {}

		if alive(self._laser_color) then
			local l_hue = node:item("laser_hue")
			local l_sat = node:item("laser_sat")
			local l_val = node:item("laser_val")

			if l_hue and l_sat and l_val then
				local r, g, b = CoreMath.hsv_to_rgb(l_hue:value(), l_sat:value(), l_val:value())
				local col = Color(r, g, b)

				self._laser_color:set_color(col)

				colors.laser = col
			end
		end

		if alive(self._flashlight_color) then
			local f_hue = node:item("flashlight_hue")
			local f_sat = node:item("flashlight_sat")
			local f_val = node:item("flashlight_val")

			if f_hue and f_sat and f_val then
				local r, g, b = CoreMath.hsv_to_rgb(f_hue:value(), f_sat:value(), f_val:value())
				local col = Color(r, g, b)

				self._flashlight_color:set_color(col)

				colors.flashlight = col
			end
		end

		return colors
	elseif mod_td.stock_data then
		local config = {}

		if alive(self._flashlight_color) then
			local f_val = node:item("flashlight_val")
			config.fold = f_val:value()
		end
		if alive(self._laser_color) then
			local l_val = node:item("laser_val")
			config.length = l_val:value()
		end
		if alive(self._height_color) then
			local h_val = node:item("height_val")
			config.height = h_val:value()
		end
		if alive(self._cheek_color) then
			local c_val = node:item("cheek_val")
			config.cheek = c_val:value()
		end

		local node = managers.menu:active_menu().logic:selected_node()
		local data = node:parameters().menu_component_data
		local part_id = data.name
		local slot = data.slot
		local category = data.category
		managers.blackmarket:set_part_custom_config(category, slot, part_id, config)

		--[[local wep_crafted = managers.blackmarket:get_crafted_category_slot(category, slot)
		local wep_id = wep_crafted.weapon_id
		local wep_tweak = tweak_data.weapon[wep_id]
		local wep_selectindex = wep_tweak and wep_tweak.use_data.selection_index
		local confirm = node:item("confirm")
		if wep_selectindex==1 and config.fold==1 then
			confirm._enabled = false
		else
			confirm._enabled = true
		end]]

		return config
	end
end

function MenuComponentManager:create_weapon_mod_icon_list(weapon, category, factory_id, slot)
	local icon_list = {}
	local mods_all = managers.blackmarket:get_dropable_mods_by_weapon_id(weapon)
	local crafted = managers.blackmarket:get_crafted_category(category)[slot]
	local cosmetics_ids = managers.blackmarket:get_cosmetics_by_weapon_id(weapon)

	if table.size(mods_all) > 0 then
		local weapon_factory_tweak_data = tweak_data.weapon.factory.parts
		local mods_equip = deep_clone(managers.blackmarket:get_weapon_blueprint(category, slot))
		local default_blueprint = managers.weapon_factory:get_default_blueprint_by_factory_id(factory_id)

		for _, default_part in ipairs(default_blueprint) do
			table.delete(mods_equip, default_part)
		end

		local mods = {}
		local mods_sorted = {}
		local types = {}

		if not crafted or not crafted.customize_locked then
			for id, data in pairs(mods_all) do
				mods[id] = mods[id] or {}

				for _, mod in ipairs(data) do
					table.insert(mods[id], clone(mod))
				end

				table.insert(mods_sorted, id)

				types[id] = true
			end
		end

		for _, data in pairs(mods) do
			local sort_td = tweak_data.blackmarket.weapon_mods
			local x_td, y_td, x_pc, y_pc = nil

			table.sort(data, function (x, y)
				x_td = sort_td[x[1]]
				y_td = sort_td[y[1]]
				x_pc = x_td.value or x_td.pc or x_td.pcs and x_td.pcs[1] or 10
				y_pc = y_td.value or y_td.pc or y_td.pcs and y_td.pcs[1] or 10
				x_pc = x_pc + (x[2] and tweak_data.lootdrop.global_values[x[2]].sort_number or 0)
				y_pc = y_pc + (y[2] and tweak_data.lootdrop.global_values[y[2]].sort_number or 0)

				return x_pc < y_pc or x_pc == y_pc and x[1] < y[1]
			end)
		end

		table.sort(mods_sorted, function (x, y)
			return y < x
		end)

		if table.size(cosmetics_ids) > 0 then
			types.weapon_cosmetics = true

			table.insert(mods_sorted, "weapon_cosmetics")
		end

		if crafted.cosmetics and crafted.cosmetics.bonus then
			local bonuses = tweak_data.economy:get_bonus_icons(tweak_data.blackmarket.weapon_skins[crafted.cosmetics.id].bonus)
			types.weapon_skin_bonuses = {}

			for _, texture_path in ipairs(bonuses) do
				table.insert(types.weapon_skin_bonuses, texture_path)
				table.insert(mods_sorted, texture_path)
			end
		end

		for _, name in ipairs(mods_sorted) do
			local gadget, silencer, equipped, sub_type = nil
			local is_auto = tweak_data.weapon[weapon] and tweak_data.weapon[weapon].FIRE_MODE == "auto"
			local weapon_skin_bonus = false

			if types.weapon_skin_bonuses and table.contains(types.weapon_skin_bonuses, name) then
				equipped = not managers.job:is_current_job_competitive() and not managers.weapon_factory:has_perk("bonus", crafted.factory_id, crafted.blueprint)
				weapon_skin_bonus = true
			elseif name == "weapon_cosmetics" then
				local cosmetics = managers.blackmarket:get_weapon_cosmetics(category, slot)
				equipped = not not cosmetics
				sub_type = equipped and tweak_data.blackmarket.weapon_skins[cosmetics.id] and tweak_data.blackmarket.weapon_skins[cosmetics.id].is_a_color_skin and "color_skin" or nil
			else
				for _, name_equip in pairs(mods_equip) do
					if name == weapon_factory_tweak_data[name_equip].type then
						equipped = true
						sub_type = weapon_factory_tweak_data[name_equip].sub_type
						local adds = weapon_factory_tweak_data[name_equip].adds
						if name == "gadget" then
							gadget = not (adds and #adds>0) and sub_type or nil
						end

						if sub_type == "silencer" then
							silencer = true

							break
						end

						silencer = false

						break
					end
				end
			end

			local texture = self:get_texture_from_mod_type(name, sub_type, gadget, silencer, is_auto, equipped, mods[name], types, weapon_skin_bonus, weapon)

			if texture then
				if DB:has(Idstring("texture"), texture) then
					table.insert(icon_list, {
						texture = texture,
						equipped = equipped,
						type = name,
						weapon_skin_bonus = weapon_skin_bonus
					})
				else
					Application:error("[MenuComponentManager:create_weapon_mod_icon_list]", "Missing texture for weapon mod icon", texture)
				end
			end
		end
	end

	return icon_list
end

function MenuComponentManager:get_texture_from_mod_type(type, sub_type, gadget, silencer, is_auto, equipped, mods, types, is_a_path, weapon)
	local texture = nil

	if is_a_path then
		texture = type
	elseif sub_type == "remove" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_bonus"
	elseif silencer then
		texture = "guis/textures/pd2/blackmarket/inv_mod_silencer"
	elseif type == "gadget" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_" .. (gadget or "flashlight")
	elseif type == "upper_reciever" or type == "lower_reciever" or type == "reciever" then
		--texture = "guis/textures/pd2/blackmarket/inv_mod_custom"
		--texture = "guis/textures/pd2/blackmarket/inv_mod_applied_to_gun"
	elseif type == "custom" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_" .. (sub_type or is_auto and "autofire" or "singlefire")
	elseif type == "sight" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_scope"
	elseif type == "charm" then
		--
	elseif type == "bolt" then
		--
	elseif type == "extra" then
		--
	elseif type == "exclusive_set" then
		--texture = "guis/dlcs/ja22/textures/pd2/blackmarket/inv_mod_exclusive"
		texture = "guis/textures/pd2/blackmarket/inv_mod_applied_to_gun"
	elseif type == "underbarrel" then
		if equipped then
			-- Nothing
		elseif mods and #mods > 0 then
			local weapon_factory_tweak_data = tweak_data.weapon.factory.parts
			local part_id = mods[1][1]
			type = weapon_factory_tweak_data[part_id].type
			sub_type = weapon_factory_tweak_data[part_id].sub_type
		end

		texture = "guis/textures/pd2/blackmarket/inv_mod_" .. tostring(sub_type or type)
	elseif type == "ammo" or type == "underbarrel_ammo" then
		if equipped then
			-- Nothing
		--elseif tweak_data.weapon[weapon] and tweak_data.weapon[weapon].ammo_default_sub_type then
		--	sub_type = tweak_data.weapon[weapon].ammo_default_sub_type
		elseif mods and #mods > 0 then
			local weapon_factory_tweak_data = tweak_data.weapon.factory.parts
			local part_id = mods[1][1]
			type = weapon_factory_tweak_data[part_id].type
			sub_type = weapon_factory_tweak_data[part_id].sub_type

			sub_type = "ammo_slug"
		end

		texture = "guis/textures/pd2/blackmarket/inv_mod_" .. tostring(sub_type or "ammo_slug")
	elseif type == "vertical_grip" then
		--texture = "guis/textures/pd2/blackmarket/inv_mod_vertical_grip"
	elseif type == "weapon_cosmetics" or type == "wep_cos" then
		--
	elseif type == "drag_handle" then
		--
	elseif type == "grip" then
		--
	elseif type == "a_caliber" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_singlefire"
	elseif type == "ironsights" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_second_sight"
	elseif type == "second_sight" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_scope"
	elseif type == "stock" and sub_type == "stock_adapter" then
		texture = "guis/textures/pd2/blackmarket/inv_mod_custom"
	elseif type == "stock_addon" then
		if sub_type == "tube_stock" then
			texture = "guis/textures/pd2/blackmarket/inv_mod_stock"
		else
			texture = "guis/textures/pd2/blackmarket/inv_mod_custom"
		end
	else
		texture = "guis/textures/pd2/blackmarket/inv_mod_" .. type
	end

	return texture
end



function MenuManager:show_new_player_popup(params)
	local dialog_data = {
		focus_button = 1,
		title = managers.localization:text("dialog_skip_progression_title"),
		text = managers.localization:text("dialog_skip_progression")
	}

	local function yes_func()
		managers.experience:add_points(100000000, nil, true)
		managers.money:_set_total(100000000)
		managers.money:_set_offshore(100000000)
	end

	local no_button = {
		text = managers.localization:text("dialog_skip_progression_no")
	}
	local yes_button = {
		text = managers.localization:text("dialog_skip_progression_yes"),
		callback_func = yes_func,
	}
	dialog_data.button_list = {
		no_button,
		yes_button,
	}

	managers.system_menu:show(dialog_data)
end



function NQR:Reset()
	NQR.settings = {
        nqr_wanted_sight = 2,
		nqr_retention_time = 0.2,
		nqr_secondsightangle_value = 45,
		nqr_meleehand = 2,
		nqr_meleebuttonsscheme = 1,
	}
end
function NQR:Save()
	local file = io.open( NQR._settings_path, "w+" )
	if file then
		file:write( json.encode( NQR.settings ) )
		file:close()
	end
end
function NQR:Load()
	local file = io.open( NQR._settings_path, "r" )
	if file then
		NQR:Reset() 

		local saved_settings = json.decode( file:read("*all") ) or {}
		for k, v in pairs(saved_settings) do
			NQR.settings[k] = v
		end

		file:close()
	else
		NQR:Reset()
		NQR:Save()
	end
end

NQR:Load()

Hooks:Add("LocalizationManagerPostInit", "LocalizationManagerPostInit_NQR", function( loc )
	for i, k in pairs(file.GetFiles(NQR._loc_path)) do
		if Idstring(k:match('^(.*).txt$') or ""):key()==SystemInfo:language():key() then
			loc:load_localization_file(NQR._loc_path .. k)
			break
		end
	end
	loc:load_localization_file(NQR._loc_path .. "english.txt", false)
end)

Hooks:Add( "MenuManagerInitialize", "MenuManagerInitialize_NQR", function( menu_manager )

	MenuCallbackHandler.nqr_wanted_sight_choice_callback = function(self, item)
		NQR.settings.nqr_wanted_sight = item:value()
		NQR:Save()
	end

	MenuCallbackHandler.nqr_retention_callback = function(self, item)
		NQR.settings.nqr_retention_time = item:value()
		NQR:Save()
	end

	MenuCallbackHandler.nqr_secondsightangle_callback = function(self, item)
		NQR.settings.nqr_secondsightangle_value = item:value()
		NQR:Save()
	end

	MenuCallbackHandler.nqr_meleehand_callback = function(self, item)
		NQR.settings.nqr_meleehand = item:value()
		NQR:Save()
	end

	MenuCallbackHandler.nqr_meleebuttonsscheme_callback = function(self, item)
		NQR.settings.nqr_meleebuttonsscheme = item:value()
		NQR:Save()
	end

	MenuCallbackHandler.nqr_reset_callback = function(self, item)
		NQR:Reset()
		MenuHelper:ResetItemsToDefaultValue(item, {["nqr_wanted_sight_choice"] = true}, NQR.settings.nqr_wanted_sight)
		MenuHelper:ResetItemsToDefaultValue(item, {["nqr_retention_slider"] = true}, NQR.settings.nqr_retention_time)
		MenuHelper:ResetItemsToDefaultValue(item, {["nqr_secondsightangle_slider"] = true}, NQR.settings.nqr_secondsightangle_value)
		MenuHelper:ResetItemsToDefaultValue(item, {["nqr_meleehand_choice"] = true}, NQR.settings.nqr_meleehand)
		MenuHelper:ResetItemsToDefaultValue(item, {["nqr_meleebuttonsscheme_choice"] = true}, NQR.settings.nqr_meleebuttonsscheme)
		NQR:Save()
	end

	NQR:Load()
	MenuHelper:LoadFromJsonFile( NQR._path .. "nqr_modoptions.json", NQR, NQR.settings )

end)



local bind = BLT.Keybinds:get_keybind("nqr_key_melee")
if bind and not bind:Key() then
    bind:SetKey("5")
end
local bind = BLT.Keybinds:get_keybind("nqr_key_stock")
if bind and not bind:Key() then
    bind:SetKey("b")
end
