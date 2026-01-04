-- local buttons = {}
local layouts = {}
local currentLayout = ""
local currentButtons = nil

local Button = {}
Button.disable = false
local buttonsFont = nil
local debug = function(...) end

local function pointInRect(px, py, x, y, w, h)
    return px >= x and px <= x + w and py >= y and py <= y + h
end

function Button:setFont(font)
    buttonsFont = font
    if not buttonsFont then
        print("Bad font")
    end
end

function Button:setDebug(isDebug)
    if isDebug then
        debug = print
    else
        debug = function(...) end
    end
end

function Button:createButton(opts)
    -- opts: x,y,w,h,label, onPress(btn), onRelease(btn)
    local btn = {
        x = opts.x,
        y = opts.y,
        w = opts.w,
        h = opts.h,
        label = opts.label or "",
        pressed = false,
        texture = opts.texture or nil,
        rotate = opts.rotate or 0,
        id = nil, -- touch id or "mouse"
        onPress = opts.onPress,
        onRelease = opts.onRelease or function () end,
        rectangle = opts.rectangle or false,
        invisible = opts.invisible or false,
        layout = opts.layout or "default"
    }
    local buttons = nil
    -- debug(("Search layout %s"):format(btn.layout))
    for name, layout in pairs(layouts) do
        -- debug(("Check name %s"):format(name))
        if name == btn.layout then
            buttons = layout
            break
        end
    end
    if buttons == nil then
        buttons = {}
        layouts[btn.layout] = buttons
    end
    debug(("[Buttons] Create \"%s\": x:%3i y:%3i w:%3i h%3i; layout: %s"):format(btn.label, btn.x, btn.y, btn.w, btn.h, btn.layout))
    table.insert(buttons, btn)
    if currentButtons == nil then
        currentButtons = buttons
        currentLayout = btn.layout
    end
    return btn
end

function Button:setLayout(layoutName)
    if type(layoutName) ~= "string" then
        return
    end
    for name, buttons in pairs(layouts) do
        if layoutName == name then
            currentLayout = layoutName
            currentButtons = buttons
            return
        end
    end
    debug(("[Buttons] Cant find laoyout %s. Current is %s"):format(layoutName, currentLayout))
end

function Button:draw()
    if not currentButtons or Button.disable then return end
    local font = buttonsFont or love.graphics.getFont()
    local oldFont = love.graphics.getFont()
    love.graphics.setFont(font)
    -- Рисуем кнопки
    for _, b in ipairs(currentButtons) do
        if not b.invisible then
            if b.pressed then
                love.graphics.setColor(0,0,0,0.55)
            else
                love.graphics.setColor(0,0,0,0.45)
            end
            
            local value = b.pressed and 6 or 0
            
            if b.texture then
                local bx, by = b.x + b.w *0.5, b.y + b.w *0.5
                value = b.pressed and 1 or 0.85
                love.graphics.setColor(1,1,1,value)
                local rescale = b.pressed and 1.05 or 1
                local scale = math.min(b.w / b.texture:getWidth(), b.h / b.texture:getHeight()) * rescale
                love.graphics.draw(b.texture, 
                    bx - (b.w - b.texture:getWidth()) * 0.5,
                    by - (b.h - b.texture:getHeight()) * 0.5, 
                    b.rotate, 
                    scale, scale,
                    b.texture:getWidth() * 0.5,
                    b.texture:getHeight() * 0.5
                )
            elseif b.rectangle then
                -- print("Draw button ", b.x, b.y, b.w, b.h)
                love.graphics.rectangle("fill", b.x - value, b.y  - value, b.w + value * 2, b.h + value * 2)
                love.graphics.setColor(0,0,0,0.6)
                love.graphics.setLineWidth(2)
                love.graphics.rectangle("line", b.x - value, b.y  - value, b.w + value * 2, b.h + value * 2)
            else
                local bx, by = b.x + b.w *0.5, b.y + b.w *0.5
                love.graphics.circle("fill", bx, by, b.w * 0.5 + value)
                love.graphics.setColor(1,1,1,0.06)
                love.graphics.circle("fill", bx, by, b.w * 0.4 + value)
                -- outline base
                love.graphics.setColor(0,0,0,0.6)
                love.graphics.setLineWidth(2)
                love.graphics.circle("line", bx, by, b.w * 0.5 + value)
            end
            
            local txt = b.label
            local tw = font:getWidth(txt)
            local th = font:getHeight()
            love.graphics.setColor(1, 1, 1)
            love.graphics.setFont(font)
            love.graphics.print(txt, b.x + (b.w - tw) / 2, b.y + (b.h - th) / 2)
        end
    end
    love.graphics.setFont(oldFont)
end

function Button:touchpressed(id, x, y, pressure)
    debug(("[Buttons] Pressed (%s): x:%3i y:%3i"):format(id, x, y))
    if Button.disable then
        print("Disabled!")
    end
    if not currentButtons or Button.disable then return end
    for _, b in ipairs(currentButtons) do
        if not b.pressed and pointInRect(x, y, b.x, b.y, b.w, b.h) then
            b.pressed = true
            b.id = id
            if b.onPress then b.onPress(b) end
            return true
        end
    end
    return false
end

function Button:touchmoved(id, tx, ty, dx, dy, pressure)
    if not currentButtons or Button.disable then return end
    for _, b in ipairs(currentButtons) do
        if b.id == id then
            -- если палец ушёл за пределы — не будем отпускать автоматически, но можно реализовать cancel
            return true
        end
    end
    return false
end

function Button:touchreleased(id, tx, ty, pressure)
    if not currentButtons or Button.disable then return end
    for _, b in ipairs(currentButtons) do
        if b.id == id then
            local wasPressed = b.pressed
            b.pressed = false
            b.id = nil
            if wasPressed and b.onRelease then b.onRelease(b) end
            return true
        end
    end
    return false
end

function Button:setDisable(v)
    Button.disable = v
    if Button.disable then
        for _, b in ipairs(currentButtons) do
            b.id = nil
        end    
    end
end

return Button