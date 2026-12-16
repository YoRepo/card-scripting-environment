--[[ __CARD_HEADER_START__ ]]
-- Generated: 2026-12-16T19:07:35
-- Card: Amazoness Battle Tactics  (ID: 99810060)
-- Type: Spell
-- Setcode: 0x4
--
-- Effect Text:
-- You can only use each effect of "Amazoness Battle Tactics" once per turn.
-- ① Fusion Summon 1 EARTH or WIND Fusion Monster from your Extra Deck, by shuffling its materials from
-- your hand and/or field into the Deck. If an "Amazoness" monster is in field or GY, you can also
-- shuffle monsters from your GY into the Deck as material.
-- ② You can banish this card from your GY, then target 1 "Amazoness" monster you control; it gains 500
-- ATK for each "Harpie Lady" in your GY.
--[[ __CARD_HEADER_END__ ]]

--Amazoness Battle Tactics
local s,id,o=GetID()
function s.initial_effect(c)
	--the text names "Harpie Lady" (76812113, the Normal Monster; Harpie Lady 1/2/3 and Cyber Harpie Lady carry it
	--as their alias)
	aux.AddCodeList(c,76812113)
	--(1) Fusion Summon 1 EARTH or WIND Fusion Monster, by shuffling its materials from your hand and/or field into
	--the Deck; "If an "Amazoness" monster is in field or GY", monsters in your GY can also be shuffled as material
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--(2) banish this card from your GY, then target 1 "Amazoness" monster you control; it gains 500 ATK for each
	--"Harpie Lady" in your GY
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
--(1)
--hand/field materials. Duel.GetFusionMaterial is kept to the hand and field: cards such as Amazoness Secret Arts
--make it return Extra Deck cards too, which this card's text does not allow (cf. Lady's Dragonmaid)
function s.filter1(c,e)
	return c:IsLocation(LOCATION_HAND+LOCATION_ONFIELD) and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
--"If an "Amazoness" monster is in field or GY": the text writes "your" for every other place it names, and not
--here, so either player's field and GY count, face-up on the field (cf. Return of the Duelist, The Dragon that
--Devours the Dogma, whose "on the field or in either GY" is scripted the same way)
function s.excfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x4) and c:IsType(TYPE_MONSTER)
end
function s.excon(tp)
	return Duel.IsExistingMatchingCard(s.excfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,1,nil)
end
--"...you can also shuffle monsters from your GY into the Deck as material" (cf. Mementotlan Fusion)
function s.exfilter(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
--"EARTH or WIND Fusion Monster" (cf. Elegant Tri-Mirror, Amazoness Spellcaster - Forbidden Spell Dance)
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsAttribute(ATTRIBUTE_WIND+ATTRIBUTE_EARTH) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
		if s.excon(tp) then
			local mg2=Duel.GetMatchingGroup(s.exfilter,tp,LOCATION_GRAVE,0,nil,e)
			mg1:Merge(mg2)
		end
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg3=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,mf,chkf)
			end
		end
		return res
	end
	--the GY is always declared: the condition can come true later in the chain (cf. Destiny HERO - Destro-Dogma;
	--Mementotlan Fusion declares its conditional GY the same way). Never LOCATION_GRAVE alone with a count,
	--which Necrovalley would negate
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
end
--materials the opponent cannot see are revealed, public ones highlighted, before they are shuffled
--(cf. Destiny HERO - Destro-Dogma, Magnet Bonding)
function s.cffilter(c)
	return c:IsLocation(LOCATION_HAND) or (c:IsOnField() and c:IsFacedown())
end
function s.hsfilter(c)
	return c:IsLocation(LOCATION_GRAVE) or (c:IsOnField() and c:IsFaceup())
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	--the condition is checked again at resolution
	if s.excon(tp) then
		local mg2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.exfilter),tp,LOCATION_GRAVE,0,nil,e)
		mg1:Merge(mg2)
	end
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg3=nil
	local sg2=nil
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg3=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		::cancel::
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce~=nil and not Duel.SelectYesNo(tp,ce:GetDescription())) then
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			if #mat1==0 then goto cancel end
			tc:SetMaterial(mat1)
			if mat1:IsExists(s.cffilter,1,nil) then
				local cg=mat1:Filter(s.cffilter,nil)
				Duel.ConfirmCards(1-tp,cg)
			end
			if mat1:IsExists(s.hsfilter,1,nil) then
				local hg=mat1:Filter(s.hsfilter,nil)
				Duel.HintSelection(hg)
			end
			Duel.SendtoDeck(mat1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			Duel.BreakEffect()
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		elseif ce~=nil then
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
			if #mat2==0 then goto cancel end
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
--(2)
--"Harpie Lady" by name in your GY (the IsCode(76812113) count of Harpie Lady Sisters - Triangle Ecstasy), counted
--once at resolution (cf. Heroic Call, Concours de Cuisine); a fixed gain with no stated duration (cf. Power Patron
--Portal Plugging -Sword of Mutual Destruction-, Amazoness Swordmaster). With no "Harpie Lady" in the GY it would
--change nothing, so it cannot be activated (cf. Heroic Call, Concours de Cuisine)
function s.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x4)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.atkfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,76812113) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	local ct=Duel.GetMatchingGroupCount(Card.IsCode,tp,LOCATION_GRAVE,0,nil,76812113)
	if tc:IsRelateToChain() and tc:IsFaceup() and ct>0 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(ct*500)
		tc:RegisterEffect(e1)
	end
end
