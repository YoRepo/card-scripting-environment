--[[ __CARD_HEADER_START__ ]]
-- Generated: 2026-12-16T16:19:17
-- Source DB: cards.cdb
-- Card: The Legendary Insect Queen  (ID: 26311506)
-- Type: Monster / Effect / Fusion
-- Attribute: EARTH
-- Race: Insect
-- Level: 8
-- ATK 2600 | DEF 2400
-- Scope: OCG
--
-- Effect Text:
-- 2 monsters that mention "Dark Time Wizard", and/or Level 1 EARTH Tokens
-- Must be either Fusion Summoned, or Special Summoned (from your Extra Deck) by Tributing the above
-- monsters.
-- You can only Special Summon "The Legendary Insect Queen" once per turn this way, no matter which
-- method you use.
-- If this card is Special Summoned: You can add up to 2 cards that mention "Dark Time Wizard" from
-- your GY and/or banishment to your hand.
-- Your opponent cannot target other cards you control that mention "Dark Time Wizard" with card
-- effects.
--[[ __CARD_HEADER_END__ ]]

--幻のインセクト女王
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,40235813)
	--fusion material
	c:EnableReviveLimit()
	aux.AddFusionProcFunRep(c,s.mfilter,2,true)
	aux.AddContactFusionProcedure(c,s.fsmfiler(c),LOCATION_MZONE,0,Duel.Release,REASON_SPSUMMON+REASON_MATERIAL)
	--splimit
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0:SetCondition(s.condition)
	e0:SetOperation(s.regop)
	c:RegisterEffect(e0)
	--spsummon condition
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)
	--search
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	--cannot be target
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_ONFIELD,0)
	e3:SetTarget(s.ittg)
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
end
function s.mfilter(c)
	return c:IsType(TYPE_MONSTER) and aux.IsCodeListed(c,40235813)
		or c:IsLevel(1) and c:IsFusionAttribute(ATTRIBUTE_EARTH) and c:IsType(TYPE_TOKEN)
end
function s.fsmfiler(ec)
	return  function(c)
				return c:IsReleasable(REASON_SPSUMMON) and Duel.GetFlagEffect(ec:GetControler(),id)==0
			end
end
function s.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION and Duel.GetFlagEffect(sp,id)==0
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) or re:GetHandler()==c
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
end
function s.thfilter(c)
	return c:IsFaceupEx() and aux.IsCodeListed(c,40235813) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,2,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
function s.ittg(e,c)
	return e:GetHandler()~=c and aux.IsCodeListed(c,40235813)
end
