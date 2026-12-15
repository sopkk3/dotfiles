local function encode64() -- :h vim.base64
  local lineContent = vim.api.nvim_get_current_line()
  local output = vim.fn.system("echo -n '" .. lineContent .. "'| base64")
  local newLineContent = output:gsub("\n", "")
  vim.api.nvim_set_current_line(newLineContent)
end

local function toggleQflist()
  for _, win in pairs(vim.fn.getwininfo()) do
    if win["quickfix"] == 1 then
      vim.cmd "cclose"
      return
    end
  end
  if not vim.tbl_isempty(vim.fn.getqflist()) then
    vim.cmd "copen"
  end
end

local function del_qf_item()
  local items = vim.fn.getqflist()
  local line = vim.fn.line('.')
  table.remove(items, line)
  vim.fn.setqflist(items, "r")
  vim.api.nvim_win_set_cursor(0, { line, 0 })
end

local function toggleDiff()
  for _, win in pairs(vim.fn.getwininfo()) do
    if win["tabnr"] == vim.fn.tabpagenr() and vim.wo[win.winid].diff then
      vim.cmd "diffoff!"
      return
    end
  end
  vim.cmd "windo diffthis"
end

local mappings = {
  {'n', '<leader>ww', '<cmd>update<CR>'},
  {'n', '<leader>q', '<cmd>q<CR>'},
  {'n', '<leader>aq', '<cmd>q!<CR>'},
  {'n', '<leader>QQ', '<cmd>qa<CR>'},
  {'n', '<leader>QW', '<cmd>tabclose<CR>'},
  {'n', '<leader>aQ', '<cmd>qa!<CR>'},
  {'n', 'Y', 'y$'},
  {'i', '<C-c>', '<Esc>'},
  {'n', '<leader>E', '<cmd>Explore<CR>'},
  {'n', '<Up>', '<C-y>'},
  {'n', '<Down>', '<C-e>'},
  {"n", "<leader>f", "<C-^>"},

  {'n', '<leader>w1', '1<C-w>w'},
  {'n', '<leader>w2', '2<C-w>w'},
  {'n', '<leader>w3', '3<C-w>w'},
  {'n', '<leader>w4', '4<C-w>w'},
  {'n', '<leader>w5', '5<C-w>w'},
  {'n', '<C-w>f', '<C-w>p'},

  {'i', '<A-o>',function() vim.fn.append(vim.fn.line('.'), '') end},
  {'i', '<A-O>',function() vim.fn.append(vim.fn.line('.') - 1, '') end},

  -- Terminal - Shell
  {'t', '<Esc>', '<C-\\><C-n>'},
  {'n', '<F2>', '<cmd>Run make<CR>'},
  {'n', '<leader>rr', ':Run '},
  {'n', '<leader>rq', function()
    local window = require('sopkk.utils').compile_window
    local current_process = require('sopkk.utils').current_process
    if current_process ~= nil then
      current_process:kill(9)
    end
    if window ~= nil and vim.api.nvim_win_is_valid(window) then
      vim.api.nvim_win_close(window, true)
    end
  end},
  {'n', '<leader>re', ':read !'},
  {'n', '<leader>bc', '<cmd>.!bc<CR>'},
  {'x', '<leader>bc', function()
    vim.cmd('normal! "zy')
    local result = vim.fn.system('bc', vim.fn.getreg('z') .. '\n'):gsub('\n$', '')
    vim.fn.setreg('z', result)
    vim.cmd('normal! gv"zp')
  end},

  -- Folding
  {'n', '[z', 'zfa{'},
  {'n', ']z', 'za'},

  -- Buffers, tabs and qfix list
  {'n', ']b', '<cmd>bnext<CR>'},
  {'n', '[b', '<cmd>bprevious<CR>'},
  {'n', '<leader>bd', '<cmd>bd<CR>'},
  {'n', '<leader>DD', '<cmd>call delete(expand("%")) | bdelete!<CR>'},
  {'n', '<Left>', 'gT'},
  {'n', '<Right>', 'gt'},
  {'n', '<A-.>', '<C-W>>'},
  {'n', '<A-,>', '<C-W><'},
  {'n', '<A-m>', '<C-W>+'},
  {'n', '<A-n>', '<C-W>-'},
  {'n', '<leader>od', toggleDiff},
  {'n', '<leader>os', '<cmd>set scrollbind!<CR>'},
  {'n', '<leader>ow', '<cmd>set wrap!<CR>'},
  {'n', '<leader>tn', '<cmd>tabnew<CR>'},
  {'n', '<leader>cq', toggleQflist},
  {'n', '<leader>ca', [[<cmd>caddexpr expand('%') . ':' . line('.') . ':' . ' '<CR>]]},
  {'n', '<leader>cl', '<cmd>cexpr []<CR>'},
  {'n', '<leader>ct', del_qf_item},

  {'n', '[<Space>', '<cmd>m .-2<CR>=='},
  {'v', '[<Space>', [[:move '<-2<CR>gv=gv]]},
  {'n', ']<Space>', '<cmd>m .+1<CR>=='},
  {'v', ']<Space>', [[:move '>+1<CR>gv=gv]]},

  -- Decode/Encode
  {'n', '[d', encode64}, -- <cmd>.!base64<CR> line ending also encoded
  {'n', ']d', '<cmd>.!base64 -d<CR>'},
  {'n', ']j', '<cmd>.!jq<CR>'},
  {'n', ']x', '<cmd>.!xmllint --format -<CR>'}, -- libxml
  {'v', '[=', [[:'<,'>! column -t | sed 's/ = /=/'<CR>]]},
  {'n', ']c', '<cmd>!openssl x509 -in % -noout -text<CR>'},

  -- Clipboard access is needed :help clipboard | <C-r>+ paste from + register (insert)
  {{ 'n', 'v' }, '<leader>y', '"+y'},
  {'n', '<leader>Y', '"+y$'},
  {'n', '<leader>p', '"+p'},
  {'v', '<leader>p', '"_d"+P'},
  {'v', 'p', '"_dP'},
  {'n', '<leader>cf', '<cmd>let @+ = expand("%:.")<CR>'}, -- copies file path | :h expand
  {'n', '<leader>cr', function()
    local remote = vim.fn.system('git config --get remote.origin.url')
    remote = remote:gsub("\n", "")
    if remote:sub(1, 4) == 'git@' then
      remote = remote:gsub(":", "/")
      remote = remote:gsub("git@", "https://")
    end
    vim.fn.setreg('+', remote)
  end },
  {'n', '<leader>cb', function()
    local branch = vim.fn.system('git rev-parse --abbrev-ref HEAD')
    vim.fn.setreg('+', branch)
  end },
  {'n', '<leader>cF', function()
    local remote = vim.fn.system('git config --get remote.origin.url'):gsub("\n", "")
    if remote:sub(1, 4) == 'git@' then
      remote = remote:gsub(":", "/"):gsub("git@", "https://")
    end
    remote = remote:gsub("%.git$", "")
    local branch = vim.fn.system('git rev-parse --abbrev-ref HEAD'):gsub("\n", "")
    local root = vim.fn.system('git rev-parse --show-toplevel'):gsub("\n", "")
    local file = vim.fn.expand('%:p'):sub(#root + 2)
    vim.fn.setreg('+', remote .. '/blob/' .. branch .. '/' .. file)
  end },
  {'n', '<leader>cdl', '<cmd>cd %:p:h<CR>'},
  {'n', '<leader>cdh', '<cmd>cd -<CR>'},

}

for _, v in pairs(mappings) do
  vim.keymap.set(v[1], v[2], v[3])
end
