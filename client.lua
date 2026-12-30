local ZOOM_FOV = 20.0 -- synsfelt under zoom; lavere tal = mere zoom (normalt ca. 50)
local SPEED = 10.0    -- hvor hurtigt der zoomes ind og ud

local held, running = false, false

local function run()
    running = true
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    local fov = GetGameplayCamFov()
    RenderScriptCams(true, false, 0, true, false)

    while true do
        local normal = GetGameplayCamFov()
        local wanted = held and ZOOM_FOV or normal
        fov = fov + (wanted - fov) * math.min(1.0, GetFrameTime() * SPEED)
        if not held and math.abs(normal - fov) < 0.5 then break end

        -- samme sted og retning som det normale kamera, kun smallere synsfelt
        local pos, rot = GetGameplayCamCoord(), GetGameplayCamRot(2)
        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetCamRot(cam, rot.x, rot.y, rot.z, 2)
        SetCamFov(cam, fov)
        Wait(0)
    end

    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
    running = false
end

RegisterCommand('+zoomcam', function()
    held = true
    if not running then CreateThread(run) end
end, false)

RegisterCommand('-zoomcam', function()
    held = false
end, false)

RegisterKeyMapping('+zoomcam', 'Zoom (hold)', 'MOUSE_BUTTON', 'MOUSE_MIDDLE')

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and running then
        RenderScriptCams(false, false, 0, true, false)
    end
end)
