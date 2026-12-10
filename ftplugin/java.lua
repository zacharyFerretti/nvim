-- Skip jdtls entirely on machines where Java is disabled (no JDK / no jdtls)
if not require("config.languages").is_enabled("java") then
  return
end

local jdtls_path = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspaces/" .. vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")

-- jdtls ships one launcher config per OS/arch: config_{mac,linux,win}[_arm]
local uname = vim.uv.os_uname()
local os_name = ({ Darwin = "mac", Linux = "linux", Windows_NT = "win" })[uname.sysname] or "linux"
local arch = (uname.machine == "arm64" or uname.machine == "aarch64") and "_arm" or ""
local config_dir = jdtls_path .. "/config_" .. os_name .. arch

require("jdtls").start_or_attach({
  cmd = {
    "java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=ALL",
    "-Xmx1g",
    "-javaagent:" .. jdtls_path .. "/lombok.jar",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
    "-jar", vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar"),
    "-configuration", config_dir,
    "-data", workspace_dir,
  },
  root_dir = require("jdtls.setup").find_root({ ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }),
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
  settings = {
    java = {},
  },
})
