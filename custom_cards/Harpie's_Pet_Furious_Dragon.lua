--[[ __CARD_HEADER_START__ ]]
-- Generated: 2026-12-16T19:07:35
-- Card: Harpie's Pet Furious Dragon  (ID: 99810050)
-- Type: Monster / Effect / Fusion
-- Attribute: WIND
-- Race: Dragon
-- Level: 11
-- ATK 2900 | DEF 3400
-- Setcode: 0x64
--
-- Effect Text:
-- 1 "Harpie Lady" monster + 1 WIND monster
-- You can only use the ③ effect of "Harpie's Pet Furious Dragon" once per turn.
-- ① Gains 300 ATK for each "Harpie Lady" you control and in your GY.
-- ② Other EARTH and WIND monsters you control cannot be destroyed by card effects.
-- ③ If this Fusion Summoned card in its owner's control is destroyed by battle, or leaves the field by
-- an opponent's card: You can Special Summon 1 "Harpie Lady" from your GY.
--[[ __CARD_HEADER_END__ ]]

--Harpie's Pet Furious Dragon
local s,id,o=GetID()
function s.initial_effect(c)
	--the text names "Harpie Lady" (76812113, the Normal Monster; Harpie Lady 1/2/3 and Cyber Harpie Lady carry it
	--as their alias)
	aux.AddCodeList(c,76812113)
	--fusion material: 1 "Harpie Lady" monster (0x1064) + 1 WIND monster
	--no summoning condition in the text, so no EFFECT_SPSUMMON_CONDITION (cf. Invoked Sorath, Amazoness Swordmaster)
	c:EnableReviveLimit()
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1064),aux.FilterBoolFunction(Card.IsFusionAttribute,ATTRIBUTE_WIND),true)
	--(1) gains 300 ATK for each "Harpie Lady" you control and in your GY
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	--(2) other EARTH and WIND monsters you control cannot be destroyed by card effects
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	--(3) if this Fusion Summoned card in its owner's control is destroyed by battle, or leaves the field by an
	--opponent's card: Special Summon 1 "Harpie Lady" from your GY (once per turn)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
--(1)
--"Harpie Lady" is the card name: IsCode also matches the alias cards (in any location) and, in the Monster Zone
--or the GY, the cards whose name becomes "Harpie Lady". "You control" counts any face-up card so named, not
--only monsters
--(cf. Harpie's Pet Dragon, Harpie & Amazoness Rakshasa Formation)
function s.atkfilter(c)
	return c:IsFaceupEx() and c:IsCode(76812113)
end
function s.atkval(e,c)
	return Duel.GetMatchingGroupCount(s.atkfilter,c:GetControler(),LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)*300
end
--(2)
--"Other": this card only, by identity (cf. Bujingi Warg, Kewl Tune Loudness War). A face-down monster is never
--reached by the field effect, so no face-up test is needed
function s.indtg(e,c)
	return c~=e:GetHandler() and c:IsAttribute(ATTRIBUTE_WIND+ATTRIBUTE_EARTH)
end
--(3)
--one EVENT_LEAVE_FIELD trigger covers both clauses (destruction by battle is a way of leaving the field). "By an
--opponent's card" is the reason player, with no REASON_EFFECT test, so it also covers battle, costs and Tributes
--(cf. Mirrorjade the Iceblade Dragon, Grapha, Dragon Overlord of Dark World, Bayerock Dragon)
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsPreviousControler(tp)
		and (c:IsReason(REASON_BATTLE) or c:GetReasonPlayer()==1-tp)
end
function s.spfilter(c,e,tp)
	return c:IsCode(76812113) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
