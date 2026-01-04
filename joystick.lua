local joystick = {
    active = false,
    id = nil,         -- touch id / mouse id
    startX = 0,
    startY = 0,        -- позиция основания
    baseX = 0,
    baseY = 0,        -- позиция основания
    stickX = 0,
    stickY = 0,       -- позиция стикa (мир/экран)
    radius = 36,      -- радиус основания
    deadzone = 8,     -- мёртвая зона
    maxDistance = 48, -- максимальная длина стика от центра
    dx = 0,
    dy = 0,       -- позиция стикa (относительная)
    power = 0,
    buttonState = {left = false, right = false, up = false, down = false},
    lastButton = "",
    disable = false,

    setRadius = function(self, value)
        self.radius = value
        self.deadzone = self.radius * 0.15
        self.maxDistance = self.radius * 0.8
    end,

    startJoystick = function(self, id, x, y)
        if self.disable then return end 
        if self.id ~= nil then
            return false
        end
        self.active = true
        self.id = id
        self.startX = x
        self.startY = y
        self.stickX = 0
        self.stickY = 0
        return true
    end,

    moveJoystick = function(self, id, x, y)
        if self.disable then 
            self.id = nil
            return false
        end 
        if self.id ~= id then
            return false
        end
        local dx = x - self.startX
        local dy = y - self.startY
        local dist = math.sqrt(dx * dx + dy * dy)
        self.power = 0

        if dist <= self.deadzone then
            self.stickX = 0 -- self.startX
            self.stickY = 0 -- self.startY
            dx = 0
            dy = 0
            self.power = 0
        else
            dx = dx / dist
            dy = dy / dist

            if dist > self.maxDistance then
                self.power = 1.0
                dist = self.maxDistance
            else
                self.power = math.max(dist - self.deadzone, 0) / (self.maxDistance - self.deadzone)
                dx = dx * self.power
                dy = dy * self.power
            end

            self.stickX = dx * dist
            self.stickY = dy * dist
        end
        self.dx = dx
        self.dy = dy

        return true
    end,

    stopJoystick = function(self, id)
        if self.disable then 
            self.id = nil
            return 
        end 
        if self.id ~= id then
            return false
        end
        self.active = false
        self.id = nil
        self.stickX = 0 --self.startX
        self.stickY = 0 --self.startY
        self.dx = 0
        self.dy = 0
        self.power = 0
        return true
    end,

    draw = function (self)
        if self.disable then 
            self.id = nil
            self.active = false
            return 
        end 
        local alpha = 1.0
        local x, y = self.startX, self.startY

        if not self.active then
            -- retur
            alpha = 0.4
            x = self.baseX
            y = self.baseY
        end
        -- base
        love.graphics.setColor(0,0,0,0.45 * alpha)
        love.graphics.circle("fill", x, y, self.radius)
        love.graphics.setColor(1,1,1,0.06 * alpha)
        love.graphics.circle("fill", x, y, self.maxDistance)
        -- outline base
        love.graphics.setColor(0,0,0,0.6 * alpha)
        love.graphics.setLineWidth(2)
        love.graphics.circle("line", x, y, self.radius)
        -- stick
        love.graphics.setColor(1,1,1,0.9 * alpha)
        love.graphics.circle("fill", x + self.stickX, y + self.stickY, self.radius*0.45)
        -- outline stick
        love.graphics.setColor(0,0,0,0.6 * alpha)
        love.graphics.setLineWidth(2)
        love.graphics.circle("line", x + self.stickX, y + self.stickY, self.radius*0.45)
    end,

    toButton = function (self)
        if self.disable then
            return false
        end 
        if TouchJoystick.power > 0.3 then
            local angle = math.atan2(self.dy, self.dx)
            angle = angle / math.pi
            local button = ""
    
            if	angle >=  0.25 and angle < 0.75 then
                button = "down"
            elseif	angle >= 0.75 or angle <= -0.75 then
                button = "left"
            elseif (angle <=  0.25 and angle > -0.25 ) then
                button = "right"
            elseif	angle <= -0.25 and angle > -0.75 then
                button = "up"
            end

            if self.lastButton ~= "" then 
                self.buttonState[self.lastButton] = false
            end
            self.lastButton = button
            self.buttonState[button] = true
            return button
        end
        return false
    end
}

return joystick