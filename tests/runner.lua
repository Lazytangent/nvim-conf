local failed = 0

function _G.test(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  failed = failed + (ok and 0 or 1)
  io.stdout:write((ok and "ok   " or "FAIL ") .. name .. (ok and "" or "\n" .. err) .. "\n")
end

-- Run once startup has finished, as in a real session.
vim.api.nvim_create_autocmd("VimEnter", {
  callback = vim.schedule_wrap(function()
    local ok, err = xpcall(dofile, debug.traceback, vim.env.SPEC)
    if not ok then
      io.stdout:write("FAIL loading spec\n" .. err .. "\n")
    end
    -- noautocmd: org-roam would otherwise rewrite its database on exit.
    vim.cmd("noautocmd " .. ((ok and failed == 0) and "qa!" or "cquit 1"))
  end),
})
