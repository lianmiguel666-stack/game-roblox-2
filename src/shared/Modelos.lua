-- Modelos.lua (ReplicatedStorage.Shared.Modelos)
-- Monta os guardiões, os inimigos e os bonecos de treino com peças (sem malhas de fora).
local Modelos = {}

local function parte(pai, nome, tam, cf, cor, mat, transp, forma)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tam
	p.CFrame = cf
	p.Color = cor
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = transp or 0
	if forma then p.Shape = forma end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Anchored = false
	p.CastShadow = false
	p.Parent = pai
	return p
end
Modelos.parte = parte

local function soldar(a, b)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = b
	return w
end
Modelos.soldar = soldar

local function escurecer(c, f)
	return Color3.new(c.R * f, c.G * f, c.B * f)
end

---------------------------------------------------------------------------
-- GUARDIÃO
---------------------------------------------------------------------------
-- Visual de "espírito lutador": peito largo em V, cintura fina, cabeça pequena,
-- ombreiras em camadas, manoplas grandes, pernas que somem em fumaça de aura
-- (ou manto/cauda), anel de aura nas costas e um detalhe próprio de cada estilo.
-- Devolve um Model com PrimaryPart "Raiz". Juntas animáveis (Weld no "Tronco"):
-- "Pescoco", "OmbroE", "OmbroD". Tudo que fica no braço é soldado no braço.

local function clarear(c, f)
	return c:Lerp(Color3.new(1, 1, 1), f)
end

local OURO = Color3.fromRGB(255, 215, 70)
local PRISMA = {
	Color3.fromRGB(255, 120, 150), Color3.fromRGB(255, 200, 110), Color3.fromRGB(150, 255, 170),
	Color3.fromRGB(120, 210, 255), Color3.fromRGB(190, 150, 255),
}

-- proporções de cada estilo (peito, braço, cabeça, parte de baixo)
local FORMAS = {
	padrao = { cw = 2.5, ch = 1.55, cd = 1.25, aw = 0.62, ua = 1.05, fa = 1.05, fw = 0.82, punho = 0.92, hs = 0.95, lw = 0.62, baixo = "pernas" },
	golem = { cw = 3.3, ch = 1.85, cd = 1.6, aw = 0.95, ua = 1.1, fa = 1.25, fw = 1.25, punho = 1.35, hs = 0.85, lw = 0.95, baixo = "pernas" },
	fada = { cw = 1.75, ch = 1.25, cd = 1.0, aw = 0.42, ua = 0.95, fa = 0.9, fw = 0.55, punho = 0.6, hs = 1.0, lw = 0.45, baixo = "cauda" },
	ninja = { cw = 2.15, ch = 1.45, cd = 1.1, aw = 0.52, ua = 1.05, fa = 1.05, fw = 0.66, punho = 0.75, hs = 0.9, lw = 0.52, baixo = "pernas" },
	mago = { cw = 2.2, ch = 1.5, cd = 1.2, aw = 0.55, ua = 1.0, fa = 1.0, fw = 0.75, punho = 0.75, hs = 0.95, lw = 0.55, baixo = "manto" },
	relogio = { cw = 2.4, ch = 1.55, cd = 1.25, aw = 0.6, ua = 1.05, fa = 1.05, fw = 0.82, punho = 0.88, hs = 0.95, lw = 0.6, baixo = "manto" },
	celestial = { cw = 2.35, ch = 1.55, cd = 1.2, aw = 0.58, ua = 1.05, fa = 1.05, fw = 0.78, punho = 0.85, hs = 0.95, lw = 0.6, baixo = "cauda" },
	rei = { cw = 2.7, ch = 1.65, cd = 1.3, aw = 0.66, ua = 1.1, fa = 1.1, fw = 0.9, punho = 0.98, hs = 0.95, lw = 0.66, baixo = "pernas" },
	anjo = { cw = 2.3, ch = 1.5, cd = 1.2, aw = 0.56, ua = 1.05, fa = 1.0, fw = 0.75, punho = 0.82, hs = 0.95, lw = 0.6, baixo = "manto" },
}

---------------------------------------------------------------------------
-- MODELO 3D DE FORA (Meshy ou outro): se existir um modelo com o MESMO id do
-- guardião (ex.: "EmberKnight") dentro da pasta ReplicatedStorage.ModelosMeshy,
-- o jogo usa ele no lugar do guardião de blocos. Se não existir, usa os blocos.
-- Atributos opcionais no modelo importado: Altura (studs, padrão 6.5) e
-- GirarY (graus, para virar um modelo que ficou de costas).
---------------------------------------------------------------------------
local ALTURA_MESHY = 6.5

local function modeloImportado(id)
	local RS = game:GetService("ReplicatedStorage")
	local pasta = RS:FindFirstChild("ModelosMeshy")
	return pasta and pasta:FindFirstChild(id)
end
Modelos.modeloImportado = modeloImportado

local function guardiaoImportado(def, radiante, original)
	local m = Instance.new("Model")
	m.Name = "Guardiao"
	m:SetAttribute("Id", def.id)
	m:SetAttribute("Radiante", radiante == true)
	m:SetAttribute("Importado", true)
	local aura = radiante and OURO or def.corAura

	local raiz = parte(m, "Raiz", Vector3.new(1, 1, 1), CFrame.new(), def.cor, nil, 1)
	m.PrimaryPart = raiz

	local c = original:Clone()
	if c:IsA("BasePart") then
		local embrulho = Instance.new("Model")
		c.Parent = embrulho
		c = embrulho
	end
	c.Name = "Corpo"
	local pecas = {}
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.Massless = true
			d.CastShadow = false
			table.insert(pecas, d)
		end
	end
	if #pecas == 0 then
		c:Destroy()
		return nil
	end
	-- deixa do tamanho certo e com o centro na Raiz
	local altura = original:GetAttribute("Altura") or ALTURA_MESHY
	local _, tam = c:GetBoundingBox()
	if tam.Y > 0.01 then
		c:ScaleTo(c:GetScale() * altura / tam.Y)
	end
	local centro = c:GetBoundingBox()
	local giro = math.rad(original:GetAttribute("GirarY") or 0)
	local rot = centro - centro.Position
	for _, p in ipairs(pecas) do
		local rel = centro:Inverse() * p.CFrame
		p.CFrame = CFrame.Angles(0, giro, 0) * (rot * rel)
	end
	c.Parent = m
	for _, p in ipairs(pecas) do
		soldar(raiz, p)
		p.Anchored = false
	end

	-- brilho e chamas de aura (igual aos de blocos)
	local luz = Instance.new("PointLight")
	luz.Color = aura
	luz.Range = 12
	luz.Brightness = radiante and 3 or 1.6
	luz.Parent = raiz
	local ch2 = Instance.new("ParticleEmitter")
	ch2.Name = "AuraChama"
	ch2.Color = ColorSequence.new(aura, clarear(aura, 0.6))
	ch2.LightEmission = 1
	ch2.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0.1) })
	ch2.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
	ch2.Lifetime = NumberRange.new(0.5, 0.9)
	ch2.Rate = radiante and 24 or 12
	ch2.Speed = NumberRange.new(3, 5)
	ch2.EmissionDirection = Enum.NormalId.Top
	ch2.SpreadAngle = Vector2.new(35, 35)
	ch2.LockedToPart = true
	ch2.Parent = raiz
	local contorno = Instance.new("Highlight")
	contorno.FillTransparency = 1
	contorno.OutlineColor = aura
	contorno.OutlineTransparency = radiante and 0 or 0.55
	contorno.Parent = m
	if radiante then
		local brilho = Instance.new("Sparkles")
		brilho.SparkleColor = Color3.fromRGB(255, 220, 90)
		brilho.Parent = raiz
	end
	return m
end

function Modelos.guardiao(def, radiante)
	local importado = modeloImportado(def.id)
	if importado then
		local ok, m = pcall(guardiaoImportado, def, radiante, importado)
		if ok and m then return m end
		warn("[Aura Guardians] modelo importado de " .. def.id .. " deu erro, usando o de blocos: " .. tostring(m))
	end
	local m = Instance.new("Model")
	m.Name = "Guardiao"
	m:SetAttribute("Id", def.id)
	m:SetAttribute("Radiante", radiante == true)

	local estilo = def.estilo
	local ferro = def.id == "IronColossus"
	local F = FORMAS[estilo] or FORMAS.padrao
	local cor = def.cor
	local escuro = escurecer(cor, 0.68)
	local claro = clarear(cor, 0.25)
	local aura = radiante and OURO or def.corAura
	local det = radiante and OURO or (def.corDetalhe or clarear(cor, 0.5))
	local NEON = Enum.Material.Neon
	local METAL = Enum.Material.Metal
	local matCorpo = Enum.Material.SmoothPlastic
	if estilo == "golem" then matCorpo = ferro and Enum.Material.DiamondPlate or Enum.Material.Slate end
	if estilo == "guerreiro" then matCorpo = Enum.Material.Glass end
	if estilo == "mago" or estilo == "ninja" then matCorpo = Enum.Material.Fabric end
	local matDet = (estilo == "golem" and not ferro) and Enum.Material.Grass or METAL
	if estilo == "guerreiro" or estilo == "fada" then matDet = Enum.Material.SmoothPlastic end
	local matArmadura = (estilo == "guerreiro") and Enum.Material.Ice or ((estilo == "golem" and not ferro) and Enum.Material.Slate or METAL)

	local O = CFrame.new()
	local raiz = parte(m, "Raiz", Vector3.new(1, 1, 1), O, cor, nil, 1)
	m.PrimaryPart = raiz

	local cw, ch, cd = F.cw, F.ch, F.cd
	local tronco = parte(m, "Tronco", Vector3.new(cw, ch, cd), O, cor, matCorpo)
	soldar(raiz, tronco)

	-- peça presa em outra (cf já em coordenadas do modelo)
	local function P(nome, tam, cf, c, mat, tr, forma, pai)
		local p = parte(m, nome, tam, cf, c, mat or matCorpo, tr, forma)
		soldar(pai or tronco, p)
		return p
	end
	-- anel de blocos no plano XY do cf (gira em Z)
	local function anel(nome, cf, r, n, esp, prof, c, mat, tr, pai, de, ate)
		de, ate = de or 0, ate or math.pi * 2
		local passo = (ate - de) / n
		for i = 0, n - 1 do
			local a = de + (i + 0.5) * passo
			P(nome, Vector3.new(esp, r * passo * 1.12, prof), cf * CFrame.Angles(0, 0, a) * CFrame.new(r, 0, 0), c, mat, tr, nil, pai)
		end
	end

	---------------------------------------------------------------- tronco
	local abY = -ch / 2 - 0.42
	P("Abdomen", Vector3.new(cw * 0.6, 0.85, cd * 0.82), O * CFrame.new(0, abY, 0), escuro)
	for _, lado in ipairs({ -1, 1 }) do
		-- costelas em V (dão a forma de lutador)
		P("Lateral", Vector3.new(0.34, 1.0, cd * 0.78), O * CFrame.new(lado * cw * 0.36, -ch / 2 - 0.2, 0) * CFrame.Angles(0, 0, lado * 0.42), cor)
		-- placas do peitoral
		P("Peitoral", Vector3.new(cw * 0.43, ch * 0.52, 0.16), O * CFrame.new(lado * cw * 0.23, ch * 0.12, -cd / 2 - 0.06) * CFrame.Angles(0, lado * 0.12, 0), claro, matArmadura)
		P("Friso", Vector3.new(cw * 0.36, 0.07, 0.06), O * CFrame.new(lado * cw * 0.24, -ch * 0.16, -cd / 2 - 0.15) * CFrame.Angles(0, lado * 0.12, lado * 0.12), aura, NEON)
		-- gomos da barriga
		for k = 0, 1 do
			P("Gomo", Vector3.new(cw * 0.22, 0.3, 0.12), O * CFrame.new(lado * cw * 0.13, abY + 0.2 - k * 0.38, -cd * 0.41 - 0.05), cor)
		end
	end
	P("LinhaBarriga", Vector3.new(0.07, 0.75, 0.06), O * CFrame.new(0, abY, -cd * 0.41 - 0.1), aura, NEON)
	-- núcleo (gema do peito) com moldura
	P("Moldura", Vector3.new(0.12, 0.72, 0.72), O * CFrame.new(0, ch * 0.08, -cd / 2 - 0.12) * CFrame.Angles(0, math.rad(90), 0), det, matDet, 0, Enum.PartType.Cylinder)
	P("Nucleo", Vector3.new(0.5, 0.5, 0.5), O * CFrame.new(0, ch * 0.08, -cd / 2 - 0.2), aura, NEON, 0, Enum.PartType.Ball)
	-- gola e cinto
	P("Gola", Vector3.new(cw * 0.55, 0.32, cd * 0.85), O * CFrame.new(0, ch / 2 + 0.08, 0.05), det, matDet)
	local cintoY = abY - 0.5
	P("Cinto", Vector3.new(cw * 0.66, 0.3, cd * 0.88), O * CFrame.new(0, cintoY, 0), det, matDet)
	P("Fivela", Vector3.new(0.42, 0.36, 0.12), O * CFrame.new(0, cintoY, -cd * 0.44 - 0.05), aura, NEON)
	-- placas das costas
	P("Costas", Vector3.new(cw * 0.7, ch * 0.75, 0.2), O * CFrame.new(0, ch * 0.05, cd / 2 + 0.08), escuro, matArmadura)

	---------------------------------------------------------------- cabeça
	local hs = F.hs * 1.25
	local pescY = ch / 2 + 0.15
	local cabCF = O * CFrame.new(0, pescY + 0.1 + hs / 2, 0)
	local corCab = (estilo == "anjo" or estilo == "fada") and claro or cor
	local cabeca = P("Cabeca", Vector3.new(hs * 0.92, hs, hs * 0.95), cabCF, corCab)
	cabeca:FindFirstChildOfClass("WeldConstraint"):Destroy()
	local pesc = Instance.new("Weld")
	pesc.Name = "Pescoco"
	pesc.Part0 = tronco
	pesc.Part1 = cabeca
	pesc.C0 = CFrame.new(0, pescY, 0)
	pesc.C1 = CFrame.new(0, -hs / 2 - 0.1, 0)
	pesc.Parent = tronco
	P("PescocoPeca", Vector3.new(hs * 0.45, 0.35, hs * 0.45), O * CFrame.new(0, pescY + 0.05, 0), escuro)
	local function H(nome, tam, off, c, mat, tr, forma)
		return P(nome, tam, cabCF * off, c, mat, tr, forma, cabeca)
	end
	local fz = -hs * 0.475
	H("Rosto", Vector3.new(hs * 0.74, hs * 0.5, 0.08), CFrame.new(0, -0.02, fz - 0.03), escurecer(cor, 0.35))
	for _, lado in ipairs({ -1, 1 }) do
		H("Olho", Vector3.new(hs * 0.34, hs * 0.16, 0.06), CFrame.new(lado * hs * 0.19, hs * 0.03, fz - 0.08) * CFrame.Angles(0, 0, lado * 0.3), aura, NEON)
		H("OlhoMiolo", Vector3.new(hs * 0.17, hs * 0.07, 0.05), CFrame.new(lado * hs * 0.17, hs * 0.035, fz - 0.115) * CFrame.Angles(0, 0, lado * 0.3), Color3.new(1, 1, 1), NEON)
		H("Bochecha", Vector3.new(0.12, hs * 0.45, hs * 0.55), CFrame.new(lado * hs * 0.47, -hs * 0.1, -hs * 0.12), det, matDet)
	end
	H("Testa", Vector3.new(hs * 0.82, 0.14, 0.14), CFrame.new(0, hs * 0.2, fz - 0.06), det, matDet)
	H("Queixo", Vector3.new(hs * 0.42, hs * 0.18, 0.12), CFrame.new(0, -hs * 0.36, fz - 0.03), det, matDet)
	H("Boca", Vector3.new(hs * 0.3, 0.06, 0.05), CFrame.new(0, -hs * 0.2, fz - 0.07), aura, NEON, 0.2)
	H("Marca", Vector3.new(0.09, hs * 0.22, 0.05), CFrame.new(0, hs * 0.34, fz - 0.06), aura, NEON)

	---------------------------------------------------------------- braços
	for _, lado in ipairs({ -1, 1 }) do
		local nl = lado < 0 and "E" or "D"
		local aw, ua, fa, fw = F.aw, F.ua, F.fa, F.fw * 0.9
		local ombroPos = Vector3.new(lado * (cw / 2 + aw / 2 + 0.02), ch / 2 - 0.32, 0)
		local oCF = O * CFrame.new(ombroPos)
		local braco = parte(m, "Braco" .. nl, Vector3.new(aw, ua, aw), oCF * CFrame.new(0, -ua / 2 + 0.15, 0), cor, matCorpo)
		local j = Instance.new("Weld")
		j.Name = "Ombro" .. nl
		j.Part0 = tronco
		j.Part1 = braco
		j.C0 = CFrame.new(ombroPos)
		j.C1 = CFrame.new(0, ua / 2 - 0.15, 0)
		j.Parent = tronco
		local function B(nome, tam, off, c, mat, tr, forma)
			return P(nome, tam, oCF * off, c, mat, tr, forma, braco)
		end
		local cotY = -ua + 0.1
		B("OmbroBola", Vector3.new(aw * 1.3, aw * 1.3, aw * 1.3), CFrame.new(0, -0.05, 0), cor, matCorpo, 0, Enum.PartType.Ball)
		B("CotoveloBola", Vector3.new(aw * 1.05, aw * 1.05, aw * 1.05), CFrame.new(0, cotY, 0), escuro, matCorpo, 0, Enum.PartType.Ball)
		B("Cotovelo", Vector3.new(aw * 1.15, 0.3, aw * 1.15), CFrame.new(0, cotY, 0), det, matDet)
		B("Antebraco", Vector3.new(fw, fa, fw * 1.05), CFrame.new(0, cotY - fa / 2 - 0.08, -0.04), claro, matArmadura)
		B("Faixa", Vector3.new(fw * 1.06, 0.1, fw * 1.1), CFrame.new(0, cotY - fa * 0.35, -0.04), aura, NEON)
		B("Punhal", Vector3.new(fw * 1.12, 0.22, fw * 1.15), CFrame.new(0, cotY - fa - 0.05, -0.04), det, matDet)
		local tp = F.punho * 0.9
		local pY = cotY - fa - 0.18 - tp * 0.42
		B("Punho" .. nl, Vector3.new(tp, tp * 0.85, tp), CFrame.new(0, pY, -0.06), escurecer(cor, 0.8), matCorpo)
		B("Nos", Vector3.new(tp * 1.04, tp * 0.28, 0.16), CFrame.new(0, pY - tp * 0.12, -0.06 - tp / 2 - 0.04), det, matDet)
		B("NosBrilho", Vector3.new(tp * 0.9, 0.07, 0.05), CFrame.new(0, pY - tp * 0.12, -0.06 - tp / 2 - 0.13), aura, NEON)
		for k = 0, 3 do
			B("Dedo", Vector3.new(tp * 0.24, tp * 0.24, tp * 0.24), CFrame.new((k - 1.5) * tp * 0.25, pY + tp * 0.12, -0.06 - tp / 2 - 0.04), escurecer(cor, 0.8), matCorpo, 0, Enum.PartType.Ball)
		end
		B("Polegar", Vector3.new(tp * 0.3, tp * 0.3, tp * 0.3), CFrame.new(-lado * tp * 0.5, pY, -0.06 - tp * 0.25), escurecer(cor, 0.8), matCorpo, 0, Enum.PartType.Ball)
		-- manopla que abre no punho
		B("Manopla", Vector3.new(fw * 1.3, 0.34, fw * 1.3), CFrame.new(0, cotY - fa + 0.12, -0.04) * CFrame.Angles(0, 0.785, 0), det, matDet)
		-- ombreira em camadas (presa no tronco, o braço gira por dentro)
		local ombY = ombroPos.Y + 0.28
		local ox = ombroPos.X + lado * 0.05
		-- ombreira arredondada (meio cilindro deitado) + aba de placa
		local dOmb = math.min(aw * 1.8, 1.25)
		P("Ombreira", Vector3.new(cd * 0.9, dOmb, dOmb), O * CFrame.new(ox, ombY - dOmb * 0.3, 0) * CFrame.Angles(0, 0, -lado * 0.28) * CFrame.Angles(0, math.rad(90), 0), det, matDet, 0, Enum.PartType.Cylinder)
		P("OmbreiraTopo", Vector3.new(0.22, 0.22, cd * 0.95), O * CFrame.new(ox + lado * 0.05, ombY - dOmb * 0.3 + dOmb * 0.5, 0) * CFrame.Angles(0, 0, -lado * 0.28), aura, NEON, 0.1)
		P("Ombreira2", Vector3.new(aw * 1.45, 0.3, cd * 0.9), O * CFrame.new(ox + lado * 0.2, ombY - 0.3, 0) * CFrame.Angles(0, 0, -lado * 0.45), cor, matArmadura)
		P("OmbreiraBrilho", Vector3.new(aw * 1.6, 0.07, cd * 1.0), O * CFrame.new(ox + lado * 0.24, ombY - 0.49, 0) * CFrame.Angles(0, 0, -lado * 0.45), aura, NEON)
		local ponta = (estilo == "rei" or estilo == "cavaleiro" or estilo == "guerreiro")
		if ponta then
			local matP = estilo == "guerreiro" and Enum.Material.Ice or NEON
			P("EspinhoOmbro", Vector3.new(0.26, 0.8, 0.26), O * CFrame.new(ox + lado * 0.2, ombY + 0.45, 0.05) * CFrame.Angles(0, 0, -lado * 0.5), estilo == "rei" and aura or det, matP, estilo == "guerreiro" and 0.15 or 0)
		end

		-- enfeites do braço por estilo
		if estilo == "fera" then
			for k = -1, 1 do
				B("Garra", Vector3.new(0.12, 0.55, 0.12), CFrame.new(k * tp * 0.3, pY - tp * 0.55, -0.06 - tp * 0.35) * CFrame.Angles(-0.35, 0, 0), aura, NEON)
			end
			B("Pelo", Vector3.new(0.2, 0.6, 0.2), CFrame.new(lado * fw * 0.6, cotY - 0.3, 0.1) * CFrame.Angles(0, 0, lado * 0.8), aura, NEON, 0.1)
		elseif estilo == "ninja" then
			B("Lamina", Vector3.new(0.08, 1.5, 0.3), CFrame.new(lado * fw * 0.58, cotY - fa * 0.4, 0.15) * CFrame.Angles(0.35, 0, 0), aura, NEON)
		elseif estilo == "golem" then
			B("Rocha", Vector3.new(fw * 0.7, fw * 0.6, fw * 0.6), CFrame.new(lado * fw * 0.35, cotY - fa * 0.4, 0.1) * CFrame.Angles(0.4, 0.3 * lado, 0.5), escurecer(cor, 0.8), matArmadura)
			if ferro then
				for k = -1, 1, 2 do
					B("Rebite", Vector3.new(0.16, 0.16, 0.16), CFrame.new(k * fw * 0.3, cotY - fa * 0.65, -fw * 0.55), det, METAL, 0, Enum.PartType.Ball)
				end
			end
		elseif estilo == "guerreiro" and lado < 0 then
			-- escudo de gelo no braço esquerdo
			B("Escudo", Vector3.new(0.18, 1.6, 1.3), CFrame.new(lado * (fw / 2 + 0.12), cotY - fa / 2, -0.1), det, Enum.Material.Ice, 0.15)
			B("EscudoPonta", Vector3.new(0.18, 0.9, 0.9), CFrame.new(lado * (fw / 2 + 0.12), cotY - fa / 2 - 0.85, -0.1) * CFrame.Angles(math.rad(45), 0, 0), det, Enum.Material.Ice, 0.15)
			B("EscudoGema", Vector3.new(0.12, 0.5, 0.5), CFrame.new(lado * (fw / 2 + 0.24), cotY - fa / 2, -0.1) * CFrame.Angles(math.rad(45), 0, 0), aura, NEON)
		elseif estilo == "relogio" then
			B("Engrenagem", Vector3.new(0.14, fw * 1.3, fw * 1.3), CFrame.new(lado * (fw / 2 + 0.07), cotY - fa / 2, -0.04), det, METAL, 0, Enum.PartType.Cylinder)
		elseif estilo == "anjo" then
			B("Gema", Vector3.new(0.3, 0.3, 0.3), CFrame.new(0, cotY - fa / 2, -fw * 0.55), PRISMA[lado < 0 and 4 or 1], NEON, 0, Enum.PartType.Ball)
		end
	end

	---------------------------------------------------------------- parte de baixo
	local quadrilY = cintoY - 0.15
	-- saiote de placas (quase todos têm)
	if F.baixo == "pernas" then
		for _, lado in ipairs({ -1, 1 }) do
			P("Placa", Vector3.new(cw * 0.26, 0.75, 0.12), O * CFrame.new(lado * cw * 0.16, quadrilY - 0.35, -cd * 0.44) * CFrame.Angles(0.2, 0, 0), det, matDet)
			P("PlacaLado", Vector3.new(0.12, 0.7, cd * 0.7), O * CFrame.new(lado * cw * 0.34, quadrilY - 0.3, 0) * CFrame.Angles(0, 0, lado * 0.25), cor, matArmadura)
			local lw = F.lw
			local hx = lado * cw * 0.17
			local coxaCF = O * CFrame.new(hx, quadrilY - 0.1, 0) * CFrame.Angles(-0.18, 0, lado * 0.1)
			P("Coxa", Vector3.new(lw, 1.15, lw), coxaCF * CFrame.new(0, -0.55, 0), cor)
			local joelhoCF = coxaCF * CFrame.new(0, -1.15, 0)
			P("Joelho", Vector3.new(lw * 1.15, lw * 0.75, lw * 1.0), joelhoCF * CFrame.new(0, 0, -0.08), det, matDet)
			local canelaCF = joelhoCF * CFrame.Angles(0.45, 0, 0)
			P("JoelhoBola", Vector3.new(lw * 1.05, lw * 1.05, lw * 1.05), joelhoCF, escuro, matCorpo, 0, Enum.PartType.Ball)
			P("Canela", Vector3.new(lw * 1.0, 0.75, lw * 1.0), canelaCF * CFrame.new(0, -0.42, 0), claro, matArmadura)
			P("CanelaBrilho", Vector3.new(lw * 1.05, 0.08, lw * 1.05), canelaCF * CFrame.new(0, -0.62, 0), aura, NEON)
			-- a perna some num rastro de aura (o guardião flutua)
			for k, d in ipairs({ { 1.05, 0.3 }, { 0.8, 0.5 }, { 0.55, 0.68 }, { 0.32, 0.82 } }) do
				P("Rastro", Vector3.new(lw * d[1], lw * d[1], lw * d[1]), canelaCF * CFrame.new(0, -0.8 - k * lw * 0.55, 0.06 * k * k), aura, NEON, d[2], Enum.PartType.Ball)
			end
		end
	else
		-- manto (saia que abre) ou cauda de espírito
		local n = 10
		local comp = F.baixo == "manto" and 2.1 or 1.4
		for i = 0, n - 1 do
			local a = i / n * math.pi * 2
			local c = (i % 2 == 0) and cor or escuro
			P("Manto", Vector3.new(cw * 0.34, comp, 0.12), O * CFrame.new(0, quadrilY, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -cd * 0.42) * CFrame.Angles(0.3, 0, 0) * CFrame.new(0, -comp / 2, 0), c, matCorpo)
			P("MantoBarra", Vector3.new(cw * 0.34, 0.12, 0.14), O * CFrame.new(0, quadrilY, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -cd * 0.42) * CFrame.Angles(0.3, 0, 0) * CFrame.new(0, -comp + 0.06, -0.02), aura, NEON)
		end
		for k, d in ipairs({ { 0.55, 0.35 }, { 0.42, 0.5 }, { 0.3, 0.65 }, { 0.18, 0.8 } }) do
			local r = cw * d[1]
			P("Rastro", Vector3.new(r, r, r), O * CFrame.new(0, quadrilY - comp + 0.35 - k * r * 0.7, 0.1 + 0.08 * k * k), aura, NEON, d[2], Enum.PartType.Ball)
		end
	end

	---------------------------------------------------------------- anel de aura nas costas
	local anelCF = O * CFrame.new(0, ch * 0.35, cd / 2 + 0.55)
	if estilo ~= "relogio" then
		anel("AnelAura", anelCF, cw * 0.62, 18, 0.1, 0.08, aura, NEON, 0.35)
	end

	-- asa de penas: leque de lâminas a partir de um ponto das costas
	local function asa(lado, baseCF, n, comp, larg, de, ate, corF, mat, tr)
		for i = 0, n - 1 do
			local t = n == 1 and 0.5 or i / (n - 1)
			local ang = de + (ate - de) * t
			local L = comp * (0.65 + 0.35 * math.sin(t * math.pi))
			local c = type(corF) == "function" and corF(i, t) or corF
			P("Asa", Vector3.new(larg, L, 0.07), baseCF * CFrame.Angles(0.18, -lado * 0.35, -lado * ang) * CFrame.new(0, L / 2, 0), c, mat, tr)
		end
	end
	local costasCF = O * CFrame.new(0, ch * 0.2, cd / 2 + 0.25)

	---------------------------------------------------------------- estilos
	if estilo == "cavaleiro" then
		H("Elmo", Vector3.new(hs * 1.08, hs * 0.42, hs * 1.08), CFrame.new(0, hs * 0.36, 0.02), det, METAL)
		H("ElmoNuca", Vector3.new(hs * 1.06, hs * 0.75, 0.2), CFrame.new(0, -hs * 0.02, hs * 0.48), det, METAL)
		H("Viseira", Vector3.new(hs * 0.9, 0.1, 0.1), CFrame.new(0, hs * 0.16, fz - 0.12), aura, NEON)
		-- penacho de fogo
		for k = 0, 4 do
			H("Penacho", Vector3.new(0.18, 0.75 - k * 0.07, 0.32), CFrame.new(0, hs * 0.62 + 0.15 - k * 0.04, -hs * 0.25 + k * 0.28) * CFrame.Angles(-0.25 - k * 0.22, 0, 0), k < 2 and aura or det, k < 2 and NEON or METAL, k < 2 and 0.1 or 0)
		end
		-- capa curta de chama
		for k = -2, 2 do
			P("Capa", Vector3.new(cw * 0.22, 2.6 - math.abs(k) * 0.25, 0.1), O * CFrame.new(k * cw * 0.17, -0.65, cd / 2 + 0.35 + math.abs(k) * 0.04) * CFrame.Angles(0.12, 0, k * 0.05), k % 2 == 0 and escurecer(cor, 0.7) or escuro, Enum.Material.Fabric)
		end
		for k = -2, 2 do
			P("CapaFogo", Vector3.new(cw * 0.18, 0.5, 0.12), O * CFrame.new(k * cw * 0.17, -2.05 + math.abs(k) * 0.12, cd / 2 + 0.55) * CFrame.Angles(0.12, 0, 0.785), aura, NEON, 0.2)
		end
	elseif estilo == "golem" then
		if ferro then
			-- fornalha no peito e chaminés
			for k = 0, 2 do
				P("Grade", Vector3.new(cw * 0.42, 0.08, 0.08), O * CFrame.new(0, -0.2 - k * 0.18, -cd / 2 - 0.12), aura, NEON)
			end
			for _, lado in ipairs({ -1, 1 }) do
				P("Chamine", Vector3.new(1.3, 0.5, 0.5), O * CFrame.new(lado * cw * 0.28, ch / 2 + 0.55, cd / 2 + 0.1) * CFrame.Angles(0, 0, math.rad(90)), det, METAL, 0, Enum.PartType.Cylinder)
				P("Fogo", Vector3.new(0.38, 0.38, 0.38), O * CFrame.new(lado * cw * 0.28, ch / 2 + 1.25, cd / 2 + 0.1), aura, NEON, 0.2, Enum.PartType.Ball)
				for k = -1, 1 do
					P("Rebite", Vector3.new(0.14, 0.14, 0.14), O * CFrame.new(lado * cw * 0.42, k * 0.4, -cd / 2 - 0.02), det, METAL, 0, Enum.PartType.Ball)
				end
			end
			H("Capacete", Vector3.new(hs * 1.1, hs * 0.3, hs * 1.1), CFrame.new(0, hs * 0.4, 0), det, METAL)
		else
			-- rachaduras de magma e pedras soltas
			P("Racha1", Vector3.new(0.09, 1.2, 0.05), O * CFrame.new(-cw * 0.32, ch * 0.05, -cd / 2 - 0.15) * CFrame.Angles(0, 0, 0.5), aura, NEON)
			P("Racha2", Vector3.new(0.09, 0.9, 0.05), O * CFrame.new(cw * 0.33, -ch * 0.05, -cd / 2 - 0.15) * CFrame.Angles(0, 0, -0.7), aura, NEON)
			for _, lado in ipairs({ -1, 1 }) do
				P("Pedra", Vector3.new(1.0, 1.0, 1.0), O * CFrame.new(lado * (cw / 2 + 0.55), ch / 2 + 0.55, 0.15), escurecer(cor, 0.85), Enum.Material.Slate, 0, Enum.PartType.Ball)
				P("Musgo", Vector3.new(0.9, 0.2, 0.9), O * CFrame.new(lado * (cw / 2 + 0.55), ch / 2 + 0.98, 0.15), det, Enum.Material.Grass)
			end
			for i = 0, 4 do
				local a = i / 5 * math.pi * 2
				P("Flutua", Vector3.new(0.35, 0.3, 0.35), anelCF * CFrame.new(math.cos(a) * cw * 0.62, math.sin(a) * cw * 0.62, 0) * CFrame.Angles(a, a * 2, 0), escurecer(cor, 0.9), Enum.Material.Slate)
			end
		end
		H("Testao", Vector3.new(hs * 1.05, hs * 0.2, hs * 0.5), CFrame.new(0, hs * 0.26, -hs * 0.3), escurecer(cor, 0.8), matArmadura)
	elseif estilo == "fada" then
		-- 4 asas de inseto (grandes em cima, pequenas embaixo)
		for _, lado in ipairs({ -1, 1 }) do
			for k, d in ipairs({ { 2.5, 1.25, 0.85, 0.3 }, { 1.6, 0.9, 2.2, -0.4 } }) do
				local base = costasCF * CFrame.new(lado * 0.2, d[4], 0) * CFrame.Angles(0.15, -lado * 0.4, -lado * d[3])
				P("Asa", Vector3.new(d[2], d[1], 0.05), base * CFrame.new(0, d[1] / 2, 0), aura, NEON, 0.55)
				P("AsaVeio", Vector3.new(0.06, d[1] * 0.95, 0.07), base * CFrame.new(0, d[1] / 2, 0), det, NEON, 0.1)
				P("AsaBorda", Vector3.new(d[2] * 0.8, 0.06, 0.07), base * CFrame.new(0, d[1] * 0.75, 0), det, NEON, 0.2)
				if k == 1 then
					P("AsaPonto", Vector3.new(0.22, 0.22, 0.1), base * CFrame.new(0, d[1] * 0.8, 0), Color3.new(1, 1, 1), NEON, 0, Enum.PartType.Ball)
				end
			end
			H("Antena", Vector3.new(0.07, 0.7, 0.07), CFrame.new(lado * hs * 0.22, hs * 0.75, -0.05) * CFrame.Angles(-0.3, 0, -lado * 0.45), det, NEON)
			H("AntenaPonta", Vector3.new(0.18, 0.18, 0.18), CFrame.new(lado * hs * 0.38, hs * 1.08, -0.18), aura, NEON, 0, Enum.PartType.Ball)
		end
		-- cabelo de folhas para trás
		for k = -2, 2 do
			H("Folha", Vector3.new(0.22, 0.12, 0.95), CFrame.new(k * hs * 0.17, hs * 0.48 - math.abs(k) * 0.04, hs * 0.25) * CFrame.Angles(0.45, k * 0.25, 0), cor, Enum.Material.SmoothPlastic)
		end
		-- fitas de vento em volta
		anel("Vento", O * CFrame.new(0, -0.6, 0) * CFrame.Angles(math.rad(90), 0, 0.3), cw * 0.75, 14, 0.06, 0.08, det, NEON, 0.4, nil, 0, math.pi * 1.3)
	elseif estilo == "guerreiro" then
		H("Elmo", Vector3.new(hs * 1.06, hs * 0.4, hs * 1.06), CFrame.new(0, hs * 0.36, 0.02), det, Enum.Material.Ice, 0.1)
		for k = -2, 2 do
			H("Coroa", Vector3.new(0.16, 0.9 - math.abs(k) * 0.18, 0.16), CFrame.new(k * hs * 0.2, hs * 0.75 - math.abs(k) * 0.08, -hs * 0.2) * CFrame.Angles(-0.15, 0, -k * 0.25), aura, NEON, 0.1)
		end
		for _, lado in ipairs({ -1, 1 }) do
			for k = 0, 2 do
				P("Cristal", Vector3.new(0.3, 1.2 - k * 0.25, 0.3), O * CFrame.new(lado * (cw / 2 + 0.2 + k * 0.25), ch / 2 + 0.6, 0.15 + k * 0.15) * CFrame.Angles(0.2 * k, 0, -lado * (0.35 + k * 0.3)), det, Enum.Material.Ice, 0.15)
			end
		end
		-- capa de gelo com pontas
		for k = -2, 2 do
			P("Capa", Vector3.new(cw * 0.2, 2.3 - math.abs(k) * 0.3, 0.1), O * CFrame.new(k * cw * 0.16, -0.55, cd / 2 + 0.35) * CFrame.Angles(0.1, 0, 0), k % 2 == 0 and escurecer(cor, 0.75) or claro, Enum.Material.Ice, 0.1)
			P("Pingente", Vector3.new(0.22, 0.22, 0.12), O * CFrame.new(k * cw * 0.16, -1.75 + math.abs(k) * 0.15, cd / 2 + 0.47) * CFrame.Angles(0, 0, 0.785), aura, NEON)
		end
	elseif estilo == "fera" then
		-- cabeça de lobo: focinho, orelhas, juba de raios
		H("Focinho", Vector3.new(hs * 0.5, hs * 0.36, hs * 0.55), CFrame.new(0, -hs * 0.18, fz - hs * 0.22), claro)
		H("Nariz", Vector3.new(hs * 0.22, hs * 0.14, 0.1), CFrame.new(0, -hs * 0.06, fz - hs * 0.5), det)
		H("Presas", Vector3.new(hs * 0.4, 0.08, 0.06), CFrame.new(0, -hs * 0.36, fz - hs * 0.45), Color3.new(1, 1, 1), NEON)
		for _, lado in ipairs({ -1, 1 }) do
			H("Orelha", Vector3.new(0.3, 0.65, 0.16), CFrame.new(lado * hs * 0.32, hs * 0.68, 0.05) * CFrame.Angles(0, 0, -lado * 0.3), cor)
			H("OrelhaDentro", Vector3.new(0.14, 0.42, 0.06), CFrame.new(lado * hs * 0.32, hs * 0.64, -0.05) * CFrame.Angles(0, 0, -lado * 0.3), aura, NEON)
		end
		for i = 0, 8 do
			local a = math.rad(-110 + i * 27.5)
			P("Juba", Vector3.new(0.22, 0.95, 0.22), O * CFrame.new(math.sin(a) * hs * 0.75, pescY + 0.35 + math.cos(a) * hs * 0.6, 0.35) * CFrame.Angles(0.3, 0, -a), aura, NEON, 0.05)
		end
		-- raio em zigue-zague no peito
		P("Raio1", Vector3.new(0.14, 0.6, 0.05), O * CFrame.new(0.12, ch * 0.32, -cd / 2 - 0.22) * CFrame.Angles(0, 0, -0.5), aura, NEON)
		P("Raio2", Vector3.new(0.14, 0.6, 0.05), O * CFrame.new(-0.05, -ch * 0.18, -cd / 2 - 0.22) * CFrame.Angles(0, 0, -0.5), aura, NEON)
		-- listras de tigre/raio nos lados
		for _, lado in ipairs({ -1, 1 }) do
			for k = 0, 1 do
				P("Listra", Vector3.new(0.5, 0.1, 0.06), O * CFrame.new(lado * cw * 0.42, ch * 0.2 - k * 0.4, -cd / 2 - 0.02) * CFrame.Angles(0, 0, lado * 0.4), det, Enum.Material.SmoothPlastic)
			end
		end
		-- cauda de raio
		local c = O * CFrame.new(0, cintoY, cd / 2)
		for k = 0, 4 do
			c = c * CFrame.Angles(k % 2 == 0 and 0.9 or -0.5, 0, 0) * CFrame.new(0, 0, 0.4)
			P("CaudaRaio", Vector3.new(0.3 - k * 0.04, 0.3 - k * 0.04, 0.85), c, k < 2 and cor or aura, k < 2 and matCorpo or NEON)
			c = c * CFrame.new(0, 0, 0.4)
		end
	elseif estilo == "ninja" then
		-- capuz, máscara de fenda única, cachecol esvoaçante
		H("Capuz", Vector3.new(hs * 1.08, hs * 0.45, hs * 1.08), CFrame.new(0, hs * 0.34, 0.04), escuro, Enum.Material.Fabric)
		H("CapuzBico", Vector3.new(hs * 0.7, hs * 0.5, hs * 0.5), CFrame.new(0, hs * 0.2, hs * 0.55) * CFrame.Angles(0.6, 0, 0), escuro, Enum.Material.Fabric)
		H("Mascara", Vector3.new(hs * 0.94, hs * 0.42, 0.14), CFrame.new(0, -hs * 0.22, fz - 0.08), det, Enum.Material.Fabric)
		H("Fenda", Vector3.new(hs * 0.7, 0.07, 0.06), CFrame.new(0, hs * 0.04, fz - 0.14), aura, NEON)
		for k = 0, 5 do
			P("Cachecol", Vector3.new(0.5 - k * 0.04, 0.12, 0.5), O * CFrame.new(cw * 0.2 + k * 0.32, ch / 2 + 0.05 - k * 0.12, cd / 2 + 0.3 + k * 0.38) * CFrame.Angles(0.15, 0.4 + k * 0.08, 0.2), k % 2 == 0 and aura or escurecer(aura, 0.6), k % 2 == 0 and NEON or Enum.Material.Fabric, k > 3 and 0.3 or 0)
			P("Cachecol", Vector3.new(0.45 - k * 0.04, 0.12, 0.45), O * CFrame.new(-cw * 0.15 - k * 0.22, ch / 2 - 0.05 - k * 0.2, cd / 2 + 0.3 + k * 0.3) * CFrame.Angles(0.3, -0.3 - k * 0.08, -0.2), k % 2 == 1 and aura or escurecer(aura, 0.6), k % 2 == 1 and NEON or Enum.Material.Fabric, k > 3 and 0.3 or 0)
		end
		-- estrela de 4 pontas nas costas
		for k = 0, 3 do
			P("Estrela", Vector3.new(0.3, 1.1, 0.06), anelCF * CFrame.Angles(0, 0, k * math.pi / 2) * CFrame.new(0, 0.5, 0.02), det, METAL)
		end
		P("EstrelaMeio", Vector3.new(0.3, 0.3, 0.1), anelCF * CFrame.new(0, 0, 0.02), aura, NEON, 0, Enum.PartType.Ball)
	elseif estilo == "mago" then
		H("Capuz", Vector3.new(hs * 1.15, hs * 0.55, hs * 1.15), CFrame.new(0, hs * 0.35, 0.06), escuro, Enum.Material.Fabric)
		H("CapuzPonta", Vector3.new(hs * 0.65, hs * 0.65, hs * 0.65), CFrame.new(0, hs * 0.7, hs * 0.35) * CFrame.Angles(0.5, 0, 0), escuro, Enum.Material.Fabric)
		H("CapuzBorda", Vector3.new(hs * 1.18, 0.1, 0.1), CFrame.new(0, hs * 0.5, -hs * 0.52), det, METAL)
		-- barbatanas na gola (ondas)
		for _, lado in ipairs({ -1, 1 }) do
			for k = 0, 2 do
				P("Onda", Vector3.new(0.1, 0.9 - k * 0.2, 0.55), O * CFrame.new(lado * (cw * 0.32 + k * 0.22), ch / 2 + 0.35 - k * 0.12, 0.15 + k * 0.1) * CFrame.Angles(0.2, 0, -lado * (0.3 + k * 0.25)), k == 0 and aura or det, k == 0 and NEON or METAL, k == 0 and 0.2 or 0)
			end
		end
		-- orbe de água flutuando com anéis
		local orbe = O * CFrame.new(0, ch / 2 + hs + 1.1, -0.2)
		P("Orbe", Vector3.new(0.9, 0.9, 0.9), orbe, aura, NEON, 0.25, Enum.PartType.Ball)
		P("OrbeMiolo", Vector3.new(0.45, 0.45, 0.45), orbe, Color3.new(1, 1, 1), NEON, 0, Enum.PartType.Ball)
		anel("Anel", orbe * CFrame.Angles(math.rad(70), 0.3, 0), 0.75, 12, 0.06, 0.06, det, NEON, 0.2)
		anel("Mare", O * CFrame.new(0, -1.3, 0) * CFrame.Angles(math.rad(90), 0, 0), cw * 0.85, 20, 0.08, 0.14, aura, NEON, 0.5)
		anel("Mare", O * CFrame.new(0, -2.2, 0) * CFrame.Angles(math.rad(90), 0, 0), cw * 0.65, 16, 0.08, 0.12, aura, NEON, 0.6)
	elseif estilo == "relogio" then
		-- auréola de engrenagem com dentes, mostrador no peito, canos
		local eng = O * CFrame.new(0, ch * 0.45, cd / 2 + 0.5)
		anel("Engrenagem", eng, cw * 0.72, 20, 0.28, 0.16, det, METAL)
		anel("EngBrilho", eng * CFrame.new(0, 0, 0.06), cw * 0.6, 20, 0.08, 0.08, aura, NEON, 0.15)
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			P("Dente", Vector3.new(0.34, 0.34, 0.18), eng * CFrame.Angles(0, 0, a) * CFrame.new(cw * 0.72 + 0.25, 0, 0), det, METAL)
		end
		for i = 0, 3 do
			P("Raio", Vector3.new(0.12, cw * 1.25, 0.1), eng * CFrame.Angles(0, 0, i * math.pi / 4), escurecer(det, 0.8), METAL)
		end
		local mostrador = O * CFrame.new(0, ch * 0.08, -cd / 2 - 0.16)
		P("Mostrador", Vector3.new(0.1, 1.05, 1.05), mostrador * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(250, 240, 210), Enum.Material.SmoothPlastic, 0, Enum.PartType.Cylinder)
		P("Ponteiro", Vector3.new(0.07, 0.4, 0.05), mostrador * CFrame.Angles(0, 0, -0.5) * CFrame.new(0, 0.18, -0.08), det, METAL)
		P("Ponteiro2", Vector3.new(0.05, 0.25, 0.05), mostrador * CFrame.Angles(0, 0, 1.9) * CFrame.new(0, 0.11, -0.08), det, METAL)
		H("Monoculo", Vector3.new(0.06, 0.36, 0.36), CFrame.new(hs * 0.19, hs * 0.04, fz - 0.12) * CFrame.Angles(0, math.rad(90), 0), det, METAL, 0, Enum.PartType.Cylinder)
		H("Chapeu", Vector3.new(hs * 0.7, hs * 0.5, hs * 0.7), CFrame.new(0, hs * 0.72, 0), det, METAL, 0, Enum.PartType.Cylinder)
		H("Aba", Vector3.new(hs * 1.15, 0.1, hs * 1.15), CFrame.new(0, hs * 0.5, 0), det, METAL)
		-- pêndulo
		P("Pendulo", Vector3.new(0.1, 2.4, 0.1), O * CFrame.new(0, cintoY - 1.3, 0.55), det, METAL)
		P("PenduloPeso", Vector3.new(0.12, 0.65, 0.65), O * CFrame.new(0, cintoY - 2.55, 0.55) * CFrame.Angles(0, math.rad(90), 0), aura, NEON, 0, Enum.PartType.Cylinder)
	elseif estilo == "celestial" then
		-- elmo de lua crescente, capa de estrelas, órbita
		H("Elmo", Vector3.new(hs * 1.05, hs * 0.38, hs * 1.05), CFrame.new(0, hs * 0.37, 0.02), det, METAL)
		anel("Lua", cabCF * CFrame.new(0, hs * 0.85, -0.1), hs * 0.5, 8, 0.12, 0.12, aura, NEON, 0, cabeca, math.rad(200), math.rad(340))
		for k = -3, 3 do
			P("Capa", Vector3.new(cw * 0.2, 3.0 - math.abs(k) * 0.22, 0.08), O * CFrame.new(k * cw * 0.15, -0.9, cd / 2 + 0.3 + math.abs(k) * 0.08) * CFrame.Angles(0.1, k * 0.08, 0), k % 2 == 0 and cor or escuro, Enum.Material.Fabric)
		end
		local estrelas = { { -0.6, 0.2 }, { 0.5, -0.3 }, { -0.2, -1.1 }, { 0.8, -1.6 }, { -0.9, -1.9 }, { 0.1, 0.5 }, { 0.3, -2.1 } }
		for _, e in ipairs(estrelas) do
			P("Estrela", Vector3.new(0.16, 0.16, 0.16), O * CFrame.new(e[1] * cw * 0.5, e[2] - 0.3, cd / 2 + 0.5), Color3.new(1, 1, 1), NEON, 0, Enum.PartType.Ball)
		end
		-- pontos no peito como constelação
		for _, e in ipairs({ { -0.35, 0.35 }, { 0.4, 0.3 }, { -0.25, -0.4 } }) do
			P("Ponto", Vector3.new(0.12, 0.12, 0.12), O * CFrame.new(e[1] * cw, e[2] * ch, -cd / 2 - 0.2), Color3.new(1, 1, 1), NEON, 0, Enum.PartType.Ball)
		end
		-- asas feitas de linhas de luz
		for _, lado in ipairs({ -1, 1 }) do
			asa(lado, costasCF * CFrame.new(lado * 0.3, 0.3, 0.1), 5, 2.8, 0.1, 0.35, 1.5, aura, NEON, 0.15)
			for i = 0, 4 do
				local ang = 0.35 + 1.15 * i / 4
				local L = 2.8 * (0.65 + 0.35 * math.sin(i / 4 * math.pi))
				P("AsaEstrela", Vector3.new(0.22, 0.22, 0.22), costasCF * CFrame.new(lado * 0.3, 0.3, 0.1) * CFrame.Angles(0.18, -lado * 0.35, -lado * ang) * CFrame.new(0, L, 0), Color3.new(1, 1, 1), NEON, 0, Enum.PartType.Ball)
			end
		end
		anel("Orbita", O * CFrame.new(0, 0.2, 0) * CFrame.Angles(math.rad(75), 0.4, 0), cw * 0.95, 22, 0.05, 0.05, Color3.new(1, 1, 1), NEON, 0.4)
	elseif estilo == "rei" then
		-- coroa alta de espinhos, gola erguida, capa enorme, fragmentos do vazio
		H("Coroa", Vector3.new(hs * 1.0, 0.22, hs * 1.0), CFrame.new(0, hs * 0.55, 0), det, METAL)
		for i = -2, 2 do
			H("PontaCoroa", Vector3.new(0.14, 0.75 - math.abs(i) * 0.15, 0.14), CFrame.new(i * hs * 0.21, hs * 0.92 - math.abs(i) * 0.08, -hs * 0.35) * CFrame.Angles(0, 0, -i * 0.12), aura, NEON)
		end
		for _, lado in ipairs({ -1, 1 }) do
			H("Chifre", Vector3.new(0.18, 0.75, 0.18), CFrame.new(lado * hs * 0.5, hs * 0.55, 0.1) * CFrame.Angles(-0.3, 0, -lado * 0.7), det, METAL)
			P("Gola", Vector3.new(0.14, 1.15, 0.9), O * CFrame.new(lado * cw * 0.3, ch / 2 + 0.5, 0.25) * CFrame.Angles(0, 0, -lado * 0.35), escuro, METAL)
			P("GolaBrilho", Vector3.new(0.06, 1.0, 0.06), O * CFrame.new(lado * cw * 0.3 - lado * 0.08, ch / 2 + 0.5, -0.17) * CFrame.Angles(0, 0, -lado * 0.35), aura, NEON)
		end
		-- veias de energia na armadura
		for _, lado in ipairs({ -1, 1 }) do
			P("Veia", Vector3.new(0.07, 0.9, 0.05), O * CFrame.new(lado * cw * 0.38, 0, -cd / 2 - 0.02) * CFrame.Angles(0, 0, lado * 0.3), aura, NEON)
		end
		for k = -3, 3 do
			P("Capa", Vector3.new(cw * 0.2, 3.6 - math.abs(k) * 0.15, 0.1), O * CFrame.new(k * cw * 0.155, -1.15, cd / 2 + 0.35 + math.abs(k) * 0.1) * CFrame.Angles(0.14, k * 0.1, 0), k % 2 == 0 and escurecer(det, 0.6) or escuro, Enum.Material.Fabric)
			P("CapaBarra", Vector3.new(cw * 0.2, 0.12, 0.12), O * CFrame.new(k * cw * 0.155, -2.95 + math.abs(k) * 0.08, cd / 2 + 0.6 + math.abs(k) * 0.1) * CFrame.Angles(0.14, k * 0.1, 0), aura, NEON)
		end
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2
			P("Fragmento", Vector3.new(0.3, 0.6, 0.12), anelCF * CFrame.new(math.cos(a) * (cw * 0.62 + 0.4), math.sin(a) * (cw * 0.62 + 0.4), 0) * CFrame.Angles(0, 0, a + 0.785), i % 2 == 0 and aura or escuro, i % 2 == 0 and NEON or Enum.Material.Glass, 0.1)
		end
	elseif estilo == "anjo" then
		-- auréola, 6 asas de penas com brilho de arco-íris, gemas
		anel("Aureola", cabCF * CFrame.new(0, hs * 0.85, 0.15) * CFrame.Angles(math.rad(90), 0, 0), hs * 0.55, 16, 0.12, 0.12, Color3.fromRGB(255, 240, 160), NEON)
		H("Diadema", Vector3.new(hs * 0.96, 0.14, hs * 0.96), CFrame.new(0, hs * 0.3, 0), det, METAL)
		H("DiademaGema", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, hs * 0.3, fz - 0.1), PRISMA[4], NEON, 0, Enum.PartType.Ball)
		for _, lado in ipairs({ -1, 1 }) do
			for k, d in ipairs({ { 0.9, 3.0, 0.3, 1.25 }, { 0.15, 2.4, 1.15, 1.9 }, { -0.6, 1.8, 1.9, 2.5 } }) do
				asa(lado, costasCF * CFrame.new(lado * 0.25, d[1], 0.05 * k), 6, d[2], 0.3, d[3], d[4], function(i)
					return (i == 5) and PRISMA[(k + i) % 5 + 1] or Color3.fromRGB(255, 255, 255)
				end, (k == 1) and Enum.Material.SmoothPlastic or NEON, k == 1 and 0 or 0.25)
			end
		end
		for i = 1, 5 do
			P("Gema", Vector3.new(0.2, 0.2, 0.2), O * CFrame.new((i - 3) * cw * 0.12, cintoY, -cd * 0.45 - 0.08), PRISMA[i], NEON, 0, Enum.PartType.Ball)
		end
	end

	-- chamas de aura subindo das costas (silhueta de "espírito")
	for k = -2, 2 do
		local alto = 3.0 - math.abs(k) * 0.55
		local cf = O * CFrame.new(k * cw * 0.22, ch * 0.4 + alto * 0.3, cd / 2 + 0.85) * CFrame.Angles(0, 0, -k * 0.25)
		P("ChamaAura", Vector3.new(0.6, alto, 0.1), cf, aura, NEON, 0.62)
		P("ChamaMiolo", Vector3.new(0.24, alto * 0.7, 0.1), cf * CFrame.new(0, -alto * 0.1, -0.05), clarear(aura, 0.55), NEON, 0.35)
		P("ChamaPonta", Vector3.new(0.34, 0.34, 0.1), cf * CFrame.new(0, alto / 2, 0) * CFrame.Angles(0, 0, 0.785), aura, NEON, 0.62)
	end

	---------------------------------------------------------------- luz e partículas
	local luz = Instance.new("PointLight")
	luz.Color = aura
	luz.Range = 12
	luz.Brightness = radiante and 2.8 or 1.8
	luz.Parent = tronco
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "Aura"
	pe.Color = ColorSequence.new(aura)
	pe.LightEmission = 1
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
	pe.Lifetime = NumberRange.new(0.6, 1.2)
	pe.Rate = radiante and 30 or 16
	pe.Speed = NumberRange.new(1, 3)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Parent = tronco
	-- chamas que sobem (o "fogo" de aura do guardião)
	local ch2 = Instance.new("ParticleEmitter")
	ch2.Name = "AuraChama"
	ch2.Color = ColorSequence.new(aura, clarear(aura, 0.6))
	ch2.LightEmission = 1
	ch2.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0.1) })
	ch2.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
	ch2.Lifetime = NumberRange.new(0.5, 0.9)
	ch2.Rate = radiante and 24 or 12
	ch2.Speed = NumberRange.new(3, 5)
	ch2.EmissionDirection = Enum.NormalId.Top
	ch2.SpreadAngle = Vector2.new(25, 25)
	ch2.LockedToPart = true
	ch2.Parent = tronco
	if radiante then
		local brilho = Instance.new("Sparkles")
		brilho.SparkleColor = Color3.fromRGB(255, 220, 90)
		brilho.Parent = tronco
	end

	return m
end

---------------------------------------------------------------------------
-- INIMIGO (vazio de dentro: "Hollow")
---------------------------------------------------------------------------
-- estilo: nil, "chifres", "coroa", "asas" (chefes)
function Modelos.inimigo(nome, cor, s, estilo, corOlho)
	local m = Instance.new("Model")
	m.Name = nome
	local base = CFrame.new()
	corOlho = corOlho or Color3.fromRGB(255, 40, 40)
	local escuro = Color3.fromRGB(25, 20, 35)

	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(2, 2, 1) * s
	hrp.CFrame = base
	hrp.Transparency = 1
	hrp.CanCollide = true
	hrp.CanQuery = true
	hrp.Parent = m
	m.PrimaryPart = hrp

	local function p(nm, tam, off, c, mat, tr, forma)
		local x = parte(m, nm, tam * s, base * CFrame.new(off * s), c, mat, tr, forma)
		x.CanQuery = true
		soldar(hrp, x)
		return x
	end
	p("Tronco", Vector3.new(2.2, 2.2, 1.3), Vector3.new(0, 0, 0), escuro, Enum.Material.SmoothPlastic)
	p("Veia", Vector3.new(0.3, 1.8, 0.1), Vector3.new(0, 0, -0.68), cor, Enum.Material.Neon)
	local cab = p("Head", Vector3.new(1.5, 1.5, 1.5), Vector3.new(0, 1.85, 0), escuro, Enum.Material.SmoothPlastic)
	cab.Name = "Head"
	p("Mascara", Vector3.new(1.35, 1.2, 0.2), Vector3.new(0, 1.85, -0.78), Color3.fromRGB(235, 230, 220), Enum.Material.SmoothPlastic)
	for _, lado in ipairs({ -1, 1 }) do
		p("Olho", Vector3.new(0.3, 0.25, 0.1), Vector3.new(lado * 0.3, 1.95, -0.9), corOlho, Enum.Material.Neon)
		p("Braco", Vector3.new(0.8, 2.2, 0.8), Vector3.new(lado * 1.55, -0.1, 0), escuro, Enum.Material.SmoothPlastic)
		p("Garra", Vector3.new(0.95, 0.6, 0.95), Vector3.new(lado * 1.55, -1.35, 0), cor, Enum.Material.Neon)
		p("Perna", Vector3.new(0.9, 2, 0.9), Vector3.new(lado * 0.55, -2.05, 0), escuro, Enum.Material.SmoothPlastic)
	end
	if estilo == "chifres" then
		for _, lado in ipairs({ -1, 1 }) do
			p("Chifre", Vector3.new(0.35, 1.2, 0.35), Vector3.new(lado * 0.6, 2.9, 0), cor, Enum.Material.Neon)
		end
		p("Boca", Vector3.new(1, 0.25, 0.1), Vector3.new(0, 1.45, -0.9), corOlho, Enum.Material.Neon)
	elseif estilo == "coroa" then
		for i = -2, 2 do
			p("Gelo", Vector3.new(0.3, 0.9 - math.abs(i) * 0.15, 0.3), Vector3.new(i * 0.3, 2.85, -0.4), cor, Enum.Material.Ice, 0.1)
		end
		for _, lado in ipairs({ -1, 1 }) do
			p("Espinho", Vector3.new(0.5, 1.4, 0.5), Vector3.new(lado * 1.4, 1.3, 0.2), cor, Enum.Material.Ice, 0.1)
		end
	elseif estilo == "asas" then
		for _, lado in ipairs({ -1, 1 }) do
			p("Asa", Vector3.new(3.5, 2.8, 0.15), Vector3.new(lado * 2.6, 0.9, 0.8), cor, Enum.Material.Neon, 0.25)
		end
		p("Aureola", Vector3.new(2, 0.2, 2), Vector3.new(0, 3, 0), corOlho, Enum.Material.Neon, 0.2)
	end

	local hum = Instance.new("Humanoid")
	hum.HipHeight = 2 * s + 0.05
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	hum.HealthDisplayDistance = 60
	hum.NameDisplayDistance = 60
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	hum.BreakJointsOnDeath = false
	hum.Parent = m

	local luz = Instance.new("PointLight")
	luz.Color = cor
	luz.Range = 8 * s
	luz.Brightness = 1
	luz.Parent = hrp
	return m
end

---------------------------------------------------------------------------
-- BONECO DE TREINO (parado, nunca morre)
---------------------------------------------------------------------------
function Modelos.boneco(cf, forte)
	local m = Instance.new("Model")
	m.Name = forte and "Iron Dummy" or "Training Dummy"
	local madeira = Color3.fromRGB(150, 105, 65)
	local saco = forte and Color3.fromRGB(120, 125, 135) or Color3.fromRGB(220, 190, 140)
	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(2.4, 3, 1.6)
	hrp.CFrame = cf * CFrame.new(0, 3.5, 0)
	hrp.Color = saco
	hrp.Material = forte and Enum.Material.Metal or Enum.Material.Fabric
	hrp.Anchored = true
	hrp.Parent = m
	m.PrimaryPart = hrp
	local poste = Instance.new("Part")
	poste.Name = "Poste"
	poste.Size = Vector3.new(0.6, 2, 0.6)
	poste.CFrame = cf * CFrame.new(0, 1, 0)
	poste.Color = madeira
	poste.Material = Enum.Material.Wood
	poste.Anchored = true
	poste.Parent = m
	local cab = Instance.new("Part")
	cab.Name = "Head"
	cab.Size = Vector3.new(1.5, 1.5, 1.5)
	cab.Shape = Enum.PartType.Ball
	cab.CFrame = cf * CFrame.new(0, 5.8, 0)
	cab.Color = saco
	cab.Material = hrp.Material
	cab.Anchored = true
	cab.Parent = m
	local alvo = Instance.new("Part")
	alvo.Name = "Alvo"
	alvo.Size = Vector3.new(1.2, 1.2, 0.1)
	alvo.CFrame = cf * CFrame.new(0, 3.6, -0.82)
	alvo.Color = Color3.fromRGB(230, 50, 50)
	alvo.Material = Enum.Material.Neon
	alvo.Anchored = true
	alvo.CanCollide = false
	alvo.Parent = m
	local hum = Instance.new("Humanoid")
	hum.MaxHealth = 1e9
	hum.Health = 1e9
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.BreakJointsOnDeath = false
	hum.Parent = m
	return m
end

return Modelos
