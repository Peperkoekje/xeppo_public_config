local eventtap = hs.eventtap
local types = eventtap.event.types
local props = eventtap.event.properties

local MIDDLE = 2
local panning = false

local function postLeft(evType, pos, src)
	local e = eventtap.event.newMouseEvent(evType, pos)
	e:setFlags({ cmd = true, shift = true })
	e:setProperty(props.mouseEventClickState, 1)
	if src then
		e:setProperty(props.mouseEventDeltaX, src:getProperty(props.mouseEventDeltaX))
		e:setProperty(props.mouseEventDeltaY, src:getProperty(props.mouseEventDeltaY))
	end
	e:post()
end

panTap = eventtap.new(
	{ types.otherMouseDown, types.otherMouseUp, types.otherMouseDragged, types.scrollWheel },
	function(e)
		local t = e:getType()

		-- Scroll events have no button number, so handle them first.
		-- Swallow them only while a middle-button pan is active.
		if t == types.scrollWheel then
			return panning
		end

		if e:getProperty(props.mouseEventButtonNumber) ~= MIDDLE then
			return false
		end

		if t == types.otherMouseDown then
			-- Check the frontmost app once per click, not on every drag event
			local app = hs.application.frontmostApplication()
			if not app or app:name() ~= "Max" then
				return false
			end
			panning = true
			postLeft(types.leftMouseDown, e:location())
			return true
		elseif t == types.otherMouseDragged and panning then
			postLeft(types.leftMouseDragged, e:location(), e)
			return true
		elseif t == types.otherMouseUp and panning then
			panning = false
			postLeft(types.leftMouseUp, e:location())
			return true
		end

		return false
	end
)
panTap:start()
