require("lib/utils/accelbyte/Telemetry")
require("lib/units/enemies/cop/CopDamage")

StatisticsManager = StatisticsManager or class()
StatisticsManager.special_unit_ids = {
	"shield",
	"spooc",
	"shadow_spooc",
	"tank",
	"tank_hw",
	"tank_green",
	"tank_black",
	"tank_skull",
	"tank_medic",
	"tank_mini",
	"taser",
	"medic",
	"sniper",
	"phalanx_minion",
	"phalanx_vip",
	"swat_turret",
	"biker_boss",
	"chavez_boss",
	"mobster_boss",
	"hector_boss",
	"hector_boss_no_armor",
	"drug_lord_boss",
	"drug_lord_boss_stealth",
	"ranchmanager",
	"marshal_marksman",
	"marshal_shield",
	"marshal_shield_break",
	"triad_boss",
	"triad_boss_no_armor",
	"deep_boss",
	"snowman_boss",
	"piggydozer"
}
StatisticsManager.JOB_STATS_VERSION = 2



function StatisticsManager:publish_to_steam(session, success, completion) end



function StatisticsManager:favourite_weapon()
	local weapon_id
	local count = 0

	for id, data in pairs(self._global.killed_by_weapon) do
		if count < data.count then
			count = data.count
			weapon_id = id
		end
	end

	local factory_id = managers.weapon_factory:get_factory_id_by_weapon_id(weapon_id)
	local nqr_name = managers.weapon_factory:get_weapon_name_by_factory_id(factory_id)

	return weapon_id and (nqr_name or managers.localization:text(tweak_data.weapon[weapon_id].name_id)) or managers.localization:text("debug_undecided")
end
function StatisticsManager:session_favourite_weapon()
	local weapon_id
	local count = 0

	for id, data in pairs(self._global.session.killed_by_weapon) do
		if count < data.count then
			count = data.count
			weapon_id = id
		end
	end

	local weapon_tweak_data = tweak_data.weapon[weapon_id]

	if not weapon_tweak_data then
		return managers.localization:text("debug_undecided")
	end

	local factory_id = managers.weapon_factory:get_factory_id_by_weapon_id(weapon_id)
	local nqr_name = managers.weapon_factory:get_weapon_name_by_factory_id(factory_id)

	return weapon_id and (nqr_name or managers.localization:text(weapon_tweak_data.name_id)) or managers.localization:text("debug_undecided")
end