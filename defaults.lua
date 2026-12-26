-- The objects of the street, by their models. Do not write here: an update replaces this file. To change a list, copy it
-- into config.lua, that one wins. A wrong name does nothing.
if Config.BankModels == nil then Config.BankModels = {
  'prop_am_atm_bluecourt_01a', 'prop_am_atm_conv_01a', 'prop_am_atm_fircroft_01a', 'prop_am_atm_fleeca_02a',
  'prop_am_atm_generic_01a', 'prop_am_atm_mazebank_01a',
} end

if Config.BinModels == nil then Config.BinModels = {
  'prop_am_bin_01a', 'prop_am_bin_01b', 'prop_am_bin_01c', 'prop_am_bin_01d', 'prop_am_bin_02a', 'prop_am_bin_02b', 'prop_am_bin_03a',
  'prop_am_bin_04a', 'prop_am_bin_04b', 'prop_am_bin_04c', 'prop_am_bin_04d', 'prop_am_bin_04e', 'prop_am_bin_05a', 'prop_am_bin_06a',
  'prop_am_bin_06b', 'prop_am_bin_06c', 'prop_am_bin_06d', 'prop_am_bin_07a', 'prop_am_bin_07b', 'prop_am_bin_07c', 'prop_am_bin_08a',
  'prop_am_bin_09a', 'prop_am_bin_10a', 'prop_am_bin_10b', 'prop_am_bin_11a', 'prop_am_bin_12a', 'prop_am_bin_13a', 'prop_am_bin_14a',
  'prop_am_bin_15a', 'prop_am_bin_16a', 'prop_am_bin_17a', 'prop_am_bin_18a', 'prop_am_bin_18b', 'prop_am_bin_18c', 'prop_am_bin_18d_coke',
  'prop_am_bin_19a', 'prop_am_bin_21a', 'prop_am_bin_22a', 'prop_am_bin_23a', 'prop_am_bin_24a', 'prop_am_bin_25a', 'prop_am_bin_26a',
  'prop_am_bin_26b', 'prop_am_bin_26c', 'prop_am_bin_27a', 'prop_am_bin_28a', 'prop_am_bin_30a', 'prop_am_bin_31a', 'prop_am_bin_32a',
  'prop_am_bin_33a', 'prop_am_bin_36a', 'prop_am_bin_37a', 'prop_am_bin_39a', 'prop_am_bin_41a', 'prop_am_bin_42a', 'prop_am_bin_airport_01a',
  'prop_am_bin_airport_02a', 'prop_am_bin_aligator_01a', 'prop_am_bin_biohazard_01a', 'prop_am_bin_cleaners_01a',
  'prop_am_bin_drugs_01a', 'prop_am_bin_drugs_01b', 'prop_am_bin_fastfood_01a', 'prop_am_bin_fastfood_02a', 'prop_am_bin_gasstation_01a',
  'prop_am_bin_int_01a', 'prop_am_bin_int_02a', 'prop_am_bin_int_03a', 'prop_am_bin_int_04a', 'prop_am_bin_int_05a', 'prop_am_bin_int_06b',
  'prop_am_bin_medical_01a', 'prop_am_bin_nm_01a', 'prop_am_bin_nm_02a', 'prop_am_bin_paper_03a', 'prop_am_bin_paper_04a', 'prop_am_bin_paper_04b',
  'prop_am_bin_recycle_01a', 'prop_am_bin_recycle_01b', 'prop_am_bin_recycle_02a', 'prop_am_bin_recycle_03a', 'prop_am_bin_recycle_03b',
  'prop_am_bin_recycle_04a', 'prop_am_bin_recycle_04b', 'prop_am_bin_recycle_06a', 'prop_am_bin_recycle_06b', 'prop_am_bin_recycle_06c',
  'prop_am_bin_recycle_06d', 'prop_am_bin_recycle_07a', 'prop_am_bin_recycle_08a', 'prop_am_bin_shred_01a', 'prop_am_bin_soiled_01a',
  'prop_am_bin_tw7', 'prop_am_dumpster_01a', 'prop_am_dumpster_01a_graffiti', 'prop_am_dumpster_01c', 'prop_am_dumpster_02a',
  'prop_am_dumpster_02a_graffiti', 'prop_am_dumpster_02b', 'prop_am_dumpster_02b_anim', 'prop_am_dumpster_02c', 'prop_am_dumpster_02d',
  'prop_am_dumpster_02e', 'prop_am_dumpster_02f_sex_robot', 'prop_am_dumpster_03a', 'prop_am_dumpster_04a', 'prop_am_dumpster_06a',
  'prop_am_dumpster_07a', 'prop_am_dumpster_07b', 'prop_am_dumpster_biohazard_01a', 'prop_am_dumpster_l_01a', 'prop_am_dumpster_l_01b',
  'prop_am_dumpster_l_01c', 'prop_am_dumpster_l_01c_wide', 'prop_am_dumpster_l_02a', 'prop_am_dumpster_l_02b', 'prop_am_dumpster_l_02c',
  'prop_am_dumpster_l_02d', 'prop_am_dumpster_l_03a', 'prop_am_dumpster_l_03b', 'prop_am_dumpster_l_03c', 'prop_am_dumpster_l_04a',
  'prop_am_dumpster_l_04b', 'prop_am_dumpster_l_04c', 'prop_am_dumpster_l_04d', 'prop_am_dumpster_l_05a', 'prop_am_dumpster_l_06a',
  'prop_am_dumpster_l_06b', 'prop_am_dumpster_l_06c', 'prop_am_dumpster_plastic_01a', 'prop_am_dumpster_plastic_01b', 'prop_am_dumpster_plastic_01c',
  'prop_am_dumpster_plastic_02a', 'prop_am_dumpster_plastic_02b',
  'prop_am_dumpster_scrap_01a', 'prop_am_dumpster_scrap_01b', 'prop_am_dumpster_scrap_02b',
  'prop_am_marina_bin_01a',
} end

if Config.SeatModels == nil then Config.SeatModels = {
  'prop_am_bench_01a', 'prop_am_bench_03a', 'prop_am_bench_03b', 'prop_am_bench_04a', 'prop_am_bench_05a', 'prop_am_bench_11a',
  'prop_am_bench_16a', 'prop_am_bench_27a', 'prop_am_bench_28a', 'prop_am_bench_wait_03b',
  'prop_am_chair_metal_01a', 'prop_am_chair_plastic_01a', 'prop_am_chair_wood_02a', 'prop_am_chair_waiting_01a', 'prop_am_chair_modern_01a',
} end

if Config.BankAmounts == nil then Config.BankAmounts = { 100, 500, 1000, 5000 } end
if Config.BankAll == nil then Config.BankAll = true end

-- A config.lua of before: Config.Bins turned the search on or off, and nothing could be thrown.
if Config.BinSearch == nil then Config.BinSearch = Config.Bins == true end
if Config.BinThrow == nil then Config.BinThrow = false end
if Config.BinKeepMinutes == nil then Config.BinKeepMinutes = 60 end
if Config.BinSlots == nil then Config.BinSlots = 20 end
if Config.BinWeight == nil then Config.BinWeight = 50000 end
if Config.BinForbidden == nil then Config.BinForbidden = { 'id_card' } end
if Config.BinItems == nil then Config.BinItems = {} end
if Config.BinNothing == nil then Config.BinNothing = 0 end
if Config.BinMost == nil then Config.BinMost = 1 end
if Config.BinMinutes == nil then Config.BinMinutes = 15 end
if Config.BinSeconds == nil then Config.BinSeconds = 30 end

-- One line of config.cfg for each thing Alt does in place of the game: set 6m_poubelles_alt 0 turns the bins off at once, 1 on. Without
-- the line, config.lua decides. The prompt of the game never comes back, on or off: that is 6m_interactions_jeu.
function AltOn(line, config)
  local v = GetConvarInt(line, -1)
  if v == -1 then return config == true end
  return v ~= 0
end
if Config.Machines == nil then Config.Machines = {} end
if Config.BankPlaces == nil then Config.BankPlaces = {} end
