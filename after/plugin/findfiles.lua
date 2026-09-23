_G.FindFiles = function(cmdarg, cmdcomplete)
    local cmd = ''
    if vim.fn.executable('rg') == 1 then
        cmd = 'rg --files'
    else
        cmd = 'find . -name .git -prune -o -type f'
    end

    local fnames = vim.fn.systemlist(cmd)
    if #cmdarg == 0 then
        return fnames
    else
        return vim.fn.matchfuzzy(fnames, cmdarg)
    end
end

vim.o.findfunc = "v:lua.FindFiles"
vim.o.wildoptions = "fuzzy"
vim.o.path = vim.o.path .. "**"

local function is_cmdline_type_find()
    local cmdline_cmd = vim.fn.split(vim.fn.getcmdline(), ' ')[1]
    return cmdline_cmd == 'find' or cmdline_cmd == 'fin'
end

vim.api.nvim_create_autocmd({ 'CmdlineChanged', 'CmdlineLeave' }, {
    pattern = { "**" },
    group = vim.api.nvim_create_augroup('CmdlineAutocompletion', { clear = true }),
    callback = function(ev)
        local function should_enable_autocomplete()
            local cmdline_cmd = vim.fn.split(vim.fn.getcmdline(), ' ')[1]
            return is_cmdline_type_find() or cmdline_cmd == 'help' or cmdline_cmd == 'h'
        end

        if ev.event == 'CmdlineChanged' and should_enable_autocomplete() then
            vim.opt.wildmode = 'noselect:lastused,full'
            vim.fn.wildtrigger()
        end

        if ev.event == 'CmdlineLeave' then
            vim.o.wildmode = 'full'
        end
    end
})

vim.keymap.set('n', '<leader>ff', ':find<space>', { desc = "Fuzzy find files" })
