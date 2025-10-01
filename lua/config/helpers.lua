local M = {}


M.ternary = function(cond, T, F)
	if cond then return T else return F end
end


return M
