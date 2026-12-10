local sync_term_cwd = function()
    local pid = vim.b.terminal_job_pid
    if not pid then
        vim.notify("Not in a terminal buffer", vim.log.levels.INFO)
        return
    end

    local handle = io.popen("lsof -p " .. pid .. " | grep cwd | awk '{ print $NF }'")
    if not handle then
        return
    end

    local dir = handle:read("*a"):gsub("%s+", "")
    handle:close()

    if vim.fn.isdirectory(dir) then
        vim.api.nvim_set_current_dir(dir)
        vim.notify("Syncing cwd to: " .. dir, vim.log.levels.INFO)
    end
end

vim.api.nvim_create_user_command("PSync", sync_term_cwd)

vim.keymap.set('t', '<leader>rn', function()
    vim.ui.input({ prompt = "te name: " }, function(input)
        if input and input ~= "" then
            vim.api.nvim_buf_set_name(0, input)
        end
    end)
end)

if vim.fn.argc() == 0 then
    local buf = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_set_current_buf(buf)
    local _ = vim.fn.jobstart(vim.o.shell, {
        term = true,
        on_exit = function(_, code) vim.notify("Exited: " .. code) end,
    })
    vim.api.nvim_buf_set_name(0, "term")
    vim.cmd("startinsert")
end
-- if vim.fn.argc() == 0 then
--     local buf = vim.api.nvim_create_buf(true, false)
--     vim.api.nvim_set_current_buf(buf)
--     local _ = vim.fn.jobstart(vim.o.shell, {
--         term = true,
--         on_exit = function(_, code) vim.notify("Exited: " .. code) end,
--     })
--     vim.api.nvim_buf_set_name(0, "term")
--     vim.cmd("startinsert")
-- end
