local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local PlayerGui = lp:WaitForChild("PlayerGui")

-- FUNGSI UTILITAS: MEMBEDAH MEMORI SCRIPT
local function attemptHack(button)
    print(">> TARGET FOUND: " .. button:GetFullName())
    
    -- 1. MENDAPATKAN KONEKSI SINYAL KLIK
    -- Kita ambil fungsi apa yang dijalankan saat tombol ini diklik
    local connections = getconnections(button.MouseButton1Click)
    
    if #connections == 0 then
        connections = getconnections(button.Activated) -- Coba tipe koneksi lain (untuk mobile/console)
    end

    print(">> FOUND CONNECTIONS: " .. #connections)

    for i, conn in pairs(connections) do
        local func = conn.Function
        
        if func then
            print(">> DISSECTING FUNCTION MEMORY...")
            
            -- 2. MEMINDAI UPVALUES (VARIABLE LOKAL TERSEMBUNYI)
            -- Kita cari variabel angka '60' (skor kamu) atau '250' (target)
            local upvalues = debug.getupvalues(func)
            
            for index, value in pairs(upvalues) do
                -- Jika kita menemukan angka yang mirip dengan skormu saat ini (60)
                -- Atau jika kita menemukan angka 0 (saldo awal)
                if type(value) == "number" then
                    print(">> VARIABLE DETECTED ["..index.."]: " .. tostring(value))
                    
                    -- HACK: UBAH MEMORI MENJADI 9999
                    debug.setupvalue(func, index, 9999)
                    print(">> MEMORY INJECTED: Variable ["..index.."] set to 9999")
                end
                
                -- Jika script menyimpan data dalam tabel/array
                if type(value) == "table" then
                    for k, v in pairs(value) do
                        if type(v) == "number" and v < 250 then
                            rawset(value, k, 9999) -- Paksa ubah angka di dalam tabel
                            print(">> TABLE MEMORY INJECTED")
                        end
                    end
                end
            end
            
            -- 3. PAKSA JALANKAN FUNGSI (BYPASS KLIK FISIK)
            print(">> EXECUTING HIJACKED FUNCTION...")
            conn:Fire() -- Ini mensimulasikan klik tapi dengan memori yang sudah kita palsukan
            
            -- Coba jalankan fungsi aslinya langsung jika metode Fire gagal
            pcall(function() func() end)
        end
    end
end

-- MAIN EXECUTION: SCANNING THE UI
local function scanForClaimButtons()
    print("STARTING SURGICAL SCAN...")
    local found = false
    
    for _, v in pairs(PlayerGui:GetDescendants()) do
        if v:IsA("TextButton") or v:IsA("ImageButton") then
            local text = ""
            if v:IsA("TextButton") then text = v.Text:lower() end
            
            if text == "claim" or v.Name:lower():match("claim") or v.Parent.Name:lower():match("sleigh") then
                found = true
                attemptHack(v)
            end
        end
    end
    
    if not found then
        warn("TOMBOL CLAIM TIDAK DITEMUKAN! Pastikan UI Event terbuka.")
    else
        print("HACK EXECUTION FINISHED.")
    end
end

scanForClaimButtons()