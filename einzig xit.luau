-- einzig xit aimbot | v2.3.2 | Discord @zerox_zl
-- Cliente Roblox/Luau; sem bibliotecas ou funções específicas de executor.
-- Física, rede, câmera e toque reais precisam de teste na experiência de destino.
-- O limite configurado é uma solicitação; a medição usa deslocamento observado.
-- Colisões e controladores do jogo podem limitar o voo, especialmente em alta velocidade.
local VERSION = "2.3.2"
local CONFIG = {
    -- Imagens enviadas ao Roblox; mantenha as permissões dos recursos.
    ArtworkAssetId = "", -- Compatibilidade: usado quando HeaderArtworkAssetId está vazio.
    HeaderArtworkAssetId = "107860051763690",
    MonogramAssetId = "89835230707877",
    InstagramLogoAssetId = "",
    DiscordLogoAssetId = "",
    -- Video MP4 precisa ser enviado ao Roblox como ativo. Informe somente o ID numérico.
    IntroVideoAssetId = "",
    IntroVideoMaxSeconds = 9,
    IntroLoadTimeout = 12,
    InstagramProfileUrl = "https://www.instagram.com/zerox_zl/",
    DiscordProfileUrl = "https://discord.com/users/1157850896097607761",
    -- Limites finitos: {mínimo, máximo, passo}. Os padrões devem estar nesses intervalos.
    -- O segundo número de flightSpeed é o teto ajustável (padrão 1000; limite lógico 5000).
    MovementLimits = {flightSpeed={25,1000,1}, groundSpeed={8,120,1}},
    FlightSpeedIncrement = 25,
    FlightDynamics = {accelerationTime=0.10,brakingTime=0.06,steeringTime=0.07,maxForce=20000000,
        sampleInterval=0.15,measurementTime=0.25,graceSeconds=0.8,stallSeconds=1.6,
        collisionMargin=0.75},
    RelationshipMode = "teams", -- "teams": equipes nativas; "custom": Adapters.customRelationship.
}
local Theme = {width=800,height=520,header=50,footer=30,sidebar=160,gap=12,padding=16,corner=14}

local LogoMasks = {
    instagram={{5,0,1,1,1},{6,0,1,1,2},{7,0,2,1,3},{9,0,14,1,4},{23,0,2,1,3},{25,0,1,1,2},{26,0,1,1,1},{4,1,1,1,3},{5,1,22,1,4},{27,1,1,1,3},{2,2,1,1,1},{3,2,11,1,4},{14,2,6,1,3},{20,2,9,1,4},{29,2,1,1,1},{2,3,4,1,4},{6,3,1,1,2},{7,3,1,1,1},{24,3,1,1,1},{25,3,1,1,2},{26,3,4,1,4},{1,4,1,1,3},{2,4,2,1,4},{4,4,1,1,3},{5,4,1,1,1},{26,4,1,1,1},{27,4,1,1,3},{28,4,2,1,4},{30,4,1,1,3},{0,5,1,1,1},{1,5,3,1,4},{4,5,1,1,1},{23,5,1,1,1},{24,5,1,1,2},{25,5,1,1,1},{27,5,1,1,1},{28,5,3,1,4},{31,5,1,1,1},{0,6,1,1,2},{1,6,2,3,4},{3,6,1,1,2},{22,6,1,1,1},{23,6,3,3,4},{26,6,1,1,1},{28,6,1,1,2},{29,6,2,3,4},{31,6,1,1,2},{0,7,1,2,3},{3,7,1,1,1},{15,7,2,1,1},{22,7,1,1,2},{26,7,1,1,2},{28,7,1,1,1},{31,7,1,2,3},{12,8,1,1,2},{13,8,1,1,3},{14,8,4,1,4},{18,8,1,1,3},{19,8,1,1,2},{26,8,1,1,1},{0,9,3,14,4},{10,9,1,1,1},{11,9,1,1,3},{12,9,8,1,4},{20,9,1,1,3},{21,9,1,1,1},{24,9,1,1,1},{29,9,3,14,4},{9,10,1,1,1},{10,10,5,1,4},{15,10,2,1,3},{17,10,5,1,4},{22,10,1,1,1},{9,11,1,1,3},{10,11,3,1,4},{13,11,1,1,1},{18,11,1,1
    discord={{7,4,1,1,1},{8,4,1,1,2},{9,4,1,1,3},{10,4,1,1,4},{11,4,1,1,3},{20,4,1,1,3},{21,4,1,1,4},{22,4,1,1,3},{23,4,1,1,2},{24,4,1,1,1},{5,5,1,1,2},{6,5,1,1,3},{7,5,5,1,4},{12,5,8,1,3},{20,5,5,1,4},{25,5,1,1,3},{26,5,1,1,2},{4,6,1,1,2},{5,6,22,1,4},{27,6,1,1,2},{3,7,1,1,1},{4,7,24,2,4},{28,7,1,1,1},{3,8,1,1,3},{28,8,1,1,3},{2,9,1,1,1},{3,9,26,2,4},{29,9,1,1,1},{2,10,1,1,3},{29,10,1,1,3},{1,11,1,1,1},{2,11,28,3,4},{30,11,1,1,1},{1,12,1,1,2},{30,12,1,1,2},{1,13,1,1,3},{30,13,1,1,3},{0,14,1,1,1},{1,14,8,1,4},{9,14,1,1,1},{11,14,1,1,1},{12,14,1,1,3},{13,14,6,1,4},{19,14,1,1,3},{20,14,1,1,1},{22,14,1,1,1},{23,14,8,1,4},{31,14,1,2,1},{0,15,1,2,2},{1,15,7,2,4},{8,15,1,1,1},{13,15,1,1,3},{14,15,4,4,4},{18,15,1,1,3},{23,15,1,1,1},{24,15,7,2,4},{13,16,1,2,2},{18,16,1,2,2},{31,16,1,1,2},{0,17,1,2,3},{1,17,6,1,4},{7,17,1,1,3},{24,17,1,1,3},{25,17,6,1,4},{31,17,1,2,3},{1,18,7,1,4},{13,18,1,1,3},{18,18,1,1,3},{24,18,7,1,4},{0,19,8,1,4},{8,19,1,1,3},{12,19,1,1,1},{13,19,6,1,4},{19,19,1,1,1},{23,1
}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local localPlayer = Players.LocalPlayer
if not localPlayer then
    warn("einzig xit aimbot: execute como LocalScript no cliente.")
    return
end
local playerGui = localPlayer:WaitForChild("PlayerGui")
local RUNTIME_NAME = "EinzigXitAimbot_Runtime_v2"
local RENDER_NAME = "EinzigXitAimbot_Camera_v2"

-- A synchronous shutdown handshake prevents duplicate UI, loops and markers.
for _,runtimeName in ipairs({RUNTIME_NAME,"EinzigXit_Runtime_v2","PainelJogadores_Runtime_v1"}) do
