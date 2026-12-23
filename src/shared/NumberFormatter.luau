local NumberFormatter = {}

local suffixes = {
    "K", 
    "M", 
    "B",
    "T",
}

function NumberFormatter.Format(number)
    local absNumber = math.abs(number)

    if absNumber < 1000 then
        return tostring(number)
    end

    local suffixIndex = 0
    
    repeat 
        number /= 1000
        absNumber /= 1000
        suffixIndex += 1
    until absNumber < 1000

    local formatted = string.format("%.1f", number)
    formatted = formatted:gsub("%.0$", "")

    local suffix = suffixes[suffixIndex]
    if not suffix then
        return formatted .. "e" .. tostring(suffixIndex * 3)
    end
    return formatted .. suffix
end

return NumberFormatter