Hooks:PostHook(IngameWaitingForRespawnState, "_setup_camera", "nqr_IngameWaitingForRespawnState:_setup_camera", function(self)
	self._camera_object:set_fov(90)
	self._last_key = nil
end)

local pos, fwd, right, up, target = Vector3(), Vector3(), Vector3(), Vector3(), Vector3()
local rot = Rotation()
Hooks:PostHook(IngameWaitingForRespawnState, "_upd_watch", "nqr_IngameWaitingForRespawnState:_upd_watch", function(self, t, dt)
	local key = self._spectator_data.watch_u_key

	local record = key and self._spectator_data.teammate_records[key]
	if not record or not alive(record.unit) then return end

	local movement = record.unit:movement()
	local head = movement and movement:get_object(Idstring("Head"))
	if not head then return end

	mvector3.set(target, movement:detect_look_dir())

	if key~=self._last_key then
		self._last_key = key
		mvector3.set(fwd, target)
	else
		mvector3.lerp(fwd, fwd, target, math.min(dt * 15, 1))
	end

	mvector3.normalize(fwd)
	mvector3.cross(right, fwd, math.UP)
	mvector3.normalize(right)
	mvector3.cross(up, right, fwd)

	head:m_position(pos)
	mvector3.set(pos, pos + right * 22 + up * 6 + fwd * 1)
	mrotation.set_look_at(rot, fwd, math.UP)

	self._camera_object:set_position(pos)
	self._camera_object:set_rotation(rot)
end)
