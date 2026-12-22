///|
/// HTML5 named character references (from the WHATWG entities
/// list). Generated; only the semicolon-terminated names are
/// used, because CommonMark requires the trailing semicolon.
/// Copyright © WHATWG (Apple, Google, Mozilla, Microsoft); the HTML
/// Standard is CC BY 4.0, and portions incorporated into source code
/// are BSD 3-Clause. See THIRD_PARTY_NOTICES.md.

///|
/// All named entities, as (name, characters) pairs, sorted by
/// name. A top-level table (decoded once at load from the
/// packed string below — front-coded names plus raw values,
/// see `src/internal/packed.mbt` and
/// `scripts/packed_table.mjs`), not a function: the old
/// function form rebuilt this 2,125-entry array on every
/// lookup, and the tuple-literal form made the JS bundle
/// several times larger.
let entity_entries : Array[(String, String)] = @internal.decode_packed_entities(
  "!'AElig#Æ#$MP#&#'acute#Á#'breve#Ă#&circ#Â$#y#А#$fr#𝔄#'grave#À#&lpha#Α#&macr#Ā#$nd#⩓#&ogo" +
  "n#Ą$$pf#𝔸#.pplyFunction#⁡#&ring#Å#%scr#𝒜$&sign#≔#'tilde#Ã#%uml#Ä!+Backslash#∖$$rv#⫧%%wed" +
  "#⌆#$cy#Б#(ecause#∵$*rnoullis#ℬ$$ta#Β#$fr#𝔅#%opf#𝔹#&reve#˘#%scr#ℬ#'umpeq#≎!&CHcy#Ч#%OPY#©" +
  "#'acute#Ć$#p#⋒%3italDifferentialD#ⅅ$'yleys#ℭ#'caron#Č$&edil#Ç$%irc#Ĉ$'onint#∰#%dot#Ċ#(ed" +
  "illa#¸$)nterDot#·#$fr#ℭ#$hi#Χ#*ircleDot#⊙('Minus#⊖(&Plus#⊕('Times#⊗#9lockwiseContourInte" +
  "gral#∲%4seCurlyDoubleQuote#”,'Quote#’#&olon#∷'#e#⩴$)ngruent#≡%%int#∯%.tourIntegral#∮$$pf" +
  "#ℂ%(roduct#∐$?unterClockwiseContourIntegral#∳#&ross#⨯#%scr#𝒞#$up#⋓%%Cap#≍!$DD#ⅅ$(otrahd#" +
  "⤑#%Jcy#Ђ#%Scy#Ѕ#%Zcy#Џ#'agger#‡$$rr#↡$%shv#⫤#'caron#Ď$#y#Д#$el#∇%$ta#Δ#$fr#𝔇#1iacritical" +
  "Acute#´-%Dot#˙/+ubleAcute#˝-'Grave#`-'Tilde#˜%&mond#⋄$-fferentialD#ⅆ#%opf#𝔻$#t#¨%%Dot#⃜%" +
  "'Equal#≐$5ubleContourIntegral#∯(%Dot#¨*)wnArrow#⇓(+LeftArrow#⇐,,RightArrow#⇔,%Tee#⫤).ong" +
  "LeftArrow#⟸0,RightArrow#⟺,,RightArrow#⟹(,RightArrow#⇒-%Tee#⊨()UpArrow#⇑*+DownArrow#⇕(-Ve" +
  "rticalBar#∥$)wnArrow#↓+%Bar#⤓+)UpArrow#⇵&'Breve#̑&1LeftRightVector#⥐*+TeeVector#⥞*(Vecto" +
  "r#↽0%Bar#⥖&0RightTeeVector#⥟+(Vector#⇁1%Bar#⥗&%Tee#⊤)'Arrow#↧&'arrow#⇓#%scr#𝒟$&trok#Đ!%E" +
  "NG#Ŋ#$TH#Ð#'acute#É#'caron#Ě$%irc#Ê$#y#Э#%dot#Ė#$fr#𝔈#'grave#È#(lement#∈#&macr#Ē$0ptySma" +
  "llSquare#◻'1VerySmallSquare#▫#&ogon#Ę$$pf#𝔼#(psilon#Ε#&qual#⩵''Tilde#≂%*ilibrium#⇌#%scr#" +
  "ℰ$$im#⩳#$ta#Η#%uml#Ë#'xists#∃$,ponentialE#ⅇ!%Fcy#Ф#$fr#𝔉#2illedSmallSquare#◼(1VerySmallS" +
  "quare#▪#%opf#𝔽$&rAll#∀$*uriertrf#ℱ#%scr#ℱ!&GJcy#Ѓ##T#>#&amma#Γ'#d#Ϝ#'breve#Ğ#'cedil#Ģ$%i" +
  "rc#Ĝ$#y#Г#%dot#Ġ#$fr#𝔊##g#⋙#%opf#𝔾#-reaterEqual#≥.&Less#⋛)+FullEqual#≧))Greater#⪢)&Less#" +
  "≷),SlantEqual#⩾)'Tilde#≳#%scr#𝒢##t#≫!(HARDcy#Ъ#&acek#ˇ$#t#^#&circ#Ĥ#$fr#ℌ#-ilbertSpace#ℋ" +
  "#%opf#ℍ$.rizontalLine#─#%scr#ℋ$&trok#Ħ#-umpDownHump#≎&'Equal#≏!&IEcy#Е#&Jlig#Ĳ#%Ocy#Ё#'a" +
  "cute#Í#&circ#Î$#y#И#%dot#İ#$fr#ℑ#'grave#Ì##m#ℑ$%acr#Ī%)ginaryI#ⅈ$'plies#⇒#$nt#∬%'egral#∫" +
  "&*rsection#⋂$.visibleComma#⁣+'Times#⁢#&ogon#Į$$pf#𝕀$$ta#Ι#%scr#ℐ#'tilde#Ĩ#&ukcy#І$$ml#Ï!" +
  "'Jcirc#Ĵ$#y#Й#$fr#𝔍#%opf#𝕁#%scr#𝒥$&ercy#Ј#&ukcy#Є!&KHcy#Х#%Jcy#Ќ#&appa#Κ#'cedil#Ķ$#y#К#$" +
  "fr#𝔎#%opf#𝕂#%scr#𝒦!&LJcy#Љ##T#<#'acute#Ĺ$&mbda#Λ$$ng#⟪$*placetrf#ℒ$$rr#↞#'caron#Ľ$&edil#" +
  "Ļ$#y#Л#1eftAngleBracket#⟨'&rrow#←+%Bar#⇤+,RightArrow#⇆&)Ceiling#⌈&/DoubleBracket#⟦(-wnTe" +
  "eVector#⥡*(Vector#⇃0%Bar#⥙&'Floor#⌊&,RightArrow#↔+(Vector#⥎&%Tee#⊣)'Arrow#↤)(Vector#⥚')r" +
  "iangle#⊲.%Bar#⧏.'Equal#⊴&.UpDownVector#⥑(+TeeVector#⥠((Vector#↿.%Bar#⥘&(Vector#↼,%Bar#⥒&" +
  "'arrow#⇐&,rightarrow#⇔$0ssEqualGreater#⋚&+FullEqual#≦&)Greater#≶&&Less#⪡&,SlantEqual#⩽&'" +
  "Tilde#≲#$fr#𝔏##l#⋘$*eftarrow#⇚#'midot#Ŀ#.ongLeftArrow#⟵*,RightArrow#⟷&,RightArrow#⟶&+lef" +
  "tarrow#⟸*,rightarrow#⟺&,rightarrow#⟹$$pf#𝕃$.werLeftArrow#↙',RightArrow#↘#%scr#ℒ$#h#↰$&tr" +
  "ok#Ł##t#≪!%Map#⤅#$cy#М#,ediumSpace# $)llintrf#ℳ#$fr#𝔐#*inusPlus#∓#%opf#𝕄#%scr#ℳ##u#Μ!&NJ" +
  "cy#Њ#'acute#Ń#'caron#Ň$&edil#Ņ$#y#Н#4egativeMediumSpace#​*,ThickSpace#​-(nSpace#​*/VeryT" +
  "hinSpace#​$4stedGreaterGreater#≫(*LessLess#≪$'wLine#\n#$fr#𝔑#(oBreak#⁠$0nBreakingSpace# $" +
  "$pf#ℕ$#t#⫬%+Congruent#≢&'upCap#≭%3DoubleVerticalBar#∦%)Element#∉&&qual#≠*'Tilde$≂̸&'xist" +
  "s#∄%)Greater#≯,'Equal#≱,+FullEqual$≧̸,)Greater$≫̸,&Less#≹,,SlantEqual$⩾̸,'Tilde#≵%.HumpD" +
  "ownHump$≎̸)'Equal$≏̸%.LeftTriangle#⋪1%Bar$⧏̸1'Equal#⋬'$ss#≮)'Equal#≰))Greater#≸)&Less$≪̸" +
  "),SlantEqual$⩽̸)'Tilde#≴%6NestedGreaterGreater$⪢̸+*LessLess$⪡̸%*Precedes#⊀-'Equal$⪯̸-,Sl" +
  "antEqual#⋠%0ReverseElement#∌&.ightTriangle#⋫2%Bar$⧐̸2'Equal#⋭%.SquareSubset$⊏̸1'Equal#⋢-" +
  "(perset$⊐̸3'Equal#⋣&'ubset$⊂⃒+'Equal#⊈'(cceeds#⊁-'Equal$⪰̸-,SlantEqual#⋡-'Tilde$≿̸'(pers" +
  "et$⊃⃒-'Equal#⊉%'Tilde#≁*'Equal#≄*+FullEqual#≇*'Tilde#≉%-VerticalBar#∤#%scr#𝒩#'tilde#Ñ##u" +
  "#Ν!'OElig#Œ#'acute#Ó#&circ#Ô$#y#О#'dblac#Ő#$fr#𝔒#'grave#Ò#&macr#Ō$%ega#Ω$'icron#Ο#%opf#𝕆" +
  "#5penCurlyDoubleQuote#“+'Quote#‘##r#⩔#%scr#𝒪$&lash#Ø#'tilde#Õ%%mes#⨷#%uml#Ö#(verBar#‾'&r" +
  "ace#⏞*%ket#⎴&-Parenthesis#⏜!*PartialD#∂#$cy#П#$fr#𝔓#$hi#Φ##i#Π#*lusMinus#±#.oincareplane" +
  "#ℌ$$pf#ℙ##r#⪻$(ecedes#≺*'Equal#⪯*,SlantEqual#≼*'Tilde#≾$%ime#″$'oduct#∏%)portion#∷,$al#∝" +
  "#%scr#𝒫$#i#Ψ!&QUOT#\"#$fr#𝔔#%opf#ℚ#%scr#𝒬!'RBarr#⤐#$EG#®#'acute#Ŕ$$ng#⟫$$rr#↠&$tl#⤖#'caro" +
  "n#Ř$&edil#Ŗ$#y#Р##e#ℜ$.verseElement#∋*,quilibrium#⇋)/UpEquilibrium#⥯#$fr#ℜ#$ho#Ρ#2ightAn" +
  "gleBracket#⟩(&rrow#→,%Bar#⇥,+LeftArrow#⇄')Ceiling#⌉'/DoubleBracket#⟧)-wnTeeVector#⥝+(Vec" +
  "tor#⇂1%Bar#⥕''Floor#⌋'%Tee#⊢*'Arrow#↦*(Vector#⥛()riangle#⊳/%Bar#⧐/'Equal#⊵'.UpDownVector" +
  "#⥏)+TeeVector#⥜)(Vector#↾/%Bar#⥔'(Vector#⇀-%Bar#⥓''arrow#⇒#%opf#ℝ$,undImplies#⥰#,rightar" +
  "row#⇛#%scr#ℛ$#h#↱#,uleDelayed#⧴!(SHCHcy#Щ$$cy#Ш#'OFTcy#Ь#'acute#Ś##c#⪼$&aron#Š$&edil#Ş$%" +
  "irc#Ŝ$#y#С#$fr#𝔖#/hortDownArrow#↓'+LeftArrow#←',RightArrow#→')UpArrow#↑#&igma#Σ#,mallCir" +
  "cle#∘#%opf#𝕊#%qrt#√$&uare#□(.Intersection#⊓((Subset#⊏.'Equal#⊑*(perset#⊐0'Equal#⊒('Union" +
  "#⊔#%scr#𝒮#%tar#⋆#$ub#⋐%%set#⋐('Equal#⊆$(cceeds#≻*'Equal#⪰*,SlantEqual#≽*'Tilde#≿%'hThat#" +
  "∋$#m#∑$#p#⋑%'erset#⊃*'Equal#⊇%%set#⋑!'THORN#Þ#&RADE#™#&SHcy#Ћ$$cy#Ц#$ab#\t$#u#Τ#'caron#Ť$" +
  "&edil#Ţ$#y#Т#$fr#𝔗#*herefore#∴%$ta#Θ$*ickSpace$  %(nSpace# #&ilde#∼''Equal#≃'+FullEqual#" +
  "≅''Tilde#≈#%opf#𝕋#*ripleDot#⃛#%scr#𝒯$&trok#Ŧ!(Uacute#Ú$$rr#↟&&ocir#⥉#&brcy#Ў%%eve#Ŭ#&cir" +
  "c#Û$#y#У#'dblac#Ű#$fr#𝔘#'grave#Ù#&macr#Ū#)nderBar#_(&race#⏟+%ket#⎵'-Parenthesis#⏝$%ion#⋃" +
  "'&Plus#⊎#&ogon#Ų$$pf#𝕌#(pArrow#↑)%Bar#⤒)+DownArrow#⇅$+DownArrow#↕$-Equilibrium#⥮$%Tee#⊥'" +
  "'Arrow#↥$'arrow#⇑$+downarrow#⇕$.perLeftArrow#↖',RightArrow#↗$$si#ϒ&%lon#Υ#&ring#Ů#%scr#𝒰" +
  "#'tilde#Ũ#%uml#Ü!'VDash#⊫#%bar#⫫#$cy#В#&dash#⊩'#l#⫦#$ee#⋁$&rbar#‖%#t#‖&)icalBar#∣*&Line#" +
  "|*+Separator#❘*'Tilde#≀%,yThinSpace# #$fr#𝔙#%opf#𝕍#%scr#𝒱#'vdash#⊪!'Wcirc#Ŵ#&edge#⋀#$fr#" +
  "𝔚#%opf#𝕎#%scr#𝒲!%Xfr#𝔛##i#Ξ#%opf#𝕏#%scr#𝒳!&YAcy#Я#%Icy#Ї#%Ucy#Ю#'acute#Ý#&circ#Ŷ$#y#Ы#$f" +
  "r#𝔜#%opf#𝕐#%scr#𝒴#%uml#Ÿ!&ZHcy#Ж#'acute#Ź#'caron#Ž$#y#З#%dot#Ż#/eroWidthSpace#​$$ta#Ζ#$f" +
  "r#ℨ#%opf#ℤ#%scr#𝒵!(aacute#á#'breve#ă##c#∾$#E$∾̳$#d#∿$%irc#â$%ute#´$#y#а#&elig#æ##f#⁡$#r#" +
  "𝔞#'grave#à#(lefsym#ℵ%$ph#ℵ$%pha#α#&macr#ā%$lg#⨿$#p#&#$nd#∧%%and#⩕%#d#⩜%'slope#⩘%#v#⩚$#g#" +
  "∠%#e#⦤%$le#∠%%msd#∡($aa#⦨)#b#⦩)#c#⦪)#d#⦫)#e#⦬)#f#⦭)#g#⦮)#h#⦯%$rt#∟'$vb#⊾)#d#⦝%%sph#∢&#t#" +
  "Å%&zarr#⍼#&ogon#ą$$pf#𝕒##p#≈$#E#⩰$&acir#⩯$#e#≊$$id#≋$$os#'$&prox#≈($eq#≊#&ring#å#%scr#𝒶$" +
  "#t#*$%ymp#≈'$eq#≍#'tilde#ã#%uml#ä#)wconint#∳$%int#⨑!&bNot#⫭#)ackcong#≌&)epsilon#϶&'prime" +
  "#‵&%sim#∽)$eq#⋍$&rvee#⊽%%wed#⌅($ge#⌅#%brk#⎵&&tbrk#⎶#&cong#≌$#y#б#&dquo#„#'ecaus#∵(#e#∵$'" +
  "mptyv#⦰$%psi#϶$&rnou#ℬ$$ta#β%#h#ℶ%&ween#≬#$fr#𝔟#'igcap#⋂&%irc#◯&$up#⋃%&odot#⨀&&plus#⨁&'t" +
  "imes#⨂%'sqcup#⨆&%tar#★%.triangledown#▽-$up#△%'uplus#⨄%%vee#⋁%'wedge#⋀#'karow#⤍#-lackloze" +
  "nge#⧫'(square#▪'*triangle#▴/&down#▾/&left#◂/'right#▸%$nk#␣$%k12#▒&#4#░%$34#▓$%ock#█#$ne$" +
  "=⃥%&quiv$≡⃥$$ot#⌐#%opf#𝕓$#t#⊥%%tom#⊥$&wtie#⋈$%xDL#╗&#R#╔&#l#╖&#r#╓%#H#═&#D#╦&#U#╩&#d#╤&#" +
  "u#╧%$UL#╝&#R#╚&#l#╜&#r#╙%#V#║&#H#╬&#L#╣&#R#╠&#h#╫&#l#╢&#r#╟%%box#⧉%$dL#╕&#R#╒&#l#┐&#r#┌%" +
  "#h#─&#D#╥&#U#╨&#d#┬&#u#┴%'minus#⊟%&plus#⊞%'times#⊠%$uL#╛&#R#╘&#l#┘&#r#└%#v#│&#H#╪&#L#╡&#" +
  "R#╞&#h#┼&#l#┤&#r#├#'prime#‵#&reve#˘$&vbar#¦#%scr#𝒷$%emi#⁏$$im#∽&#e#⋍$$ol#\\&#b#⧅&&hsub#⟈#" +
  "%ull#•&$et#•$$mp#≎&#E#⪮&#e#≏'#q#≏!(cacute#ć$#p#∩%%and#⩄%'brcup#⩉%%cap#⩋&$up#⩇%%dot#⩀%#s$" +
  "∩︀$%ret#⁁%$on#ˇ#&caps#⩍%%ron#č$&edil#ç$%irc#ĉ$%ups#⩌'$sm#⩐#%dot#ċ#&edil#¸$'mptyv#⦲$$nt#¢" +
  "&'erdot#·#$fr#𝔠#%hcy#ч$%eck#✓'&mark#✓$#i#χ#$ir#○%#E#⧃%#c#ˆ&$eq#≗&-learrowleft#↺-'right#↻" +
  "($dR#®)#S#Ⓢ)%ast#⊛)&circ#⊚)&dash#⊝%#e#≗%'fnint#⨐%%mid#⫯%&scir#⧂#&lubs#♣'%uit#♣#&olon#:'#" +
  "e#≔(#q#≔$%mma#,'#t#@%#p#∁&$fn#∘&(lement#∁(%xes#ℂ$$ng#≅&%dot#⩭%%int#∮$$pf#𝕔%%rod#∐%#y#©&$" +
  "sr#℗#&rarr#↵$%oss#✗#%scr#𝒸$$ub#⫏&#e#⫑%#p#⫐&#e#⫒#&tdot#⋯#(udarrl#⤸(#r#⤵$%epr#⋞%$sc#⋟$&lar" +
  "r#↶(#p#⤽$#p#∪%'brcap#⩈%%cap#⩆&$up#⩊%%dot#⊍%$or#⩅%#s$∪︀$&rarr#↷(#m#⤼%*lyeqprec#⋞)&succ#⋟'" +
  "%vee#⋎''wedge#⋏%%ren#¤%-vearrowleft#↶,'right#↷$%vee#⋎$%wed#⋏#)wconint#∲$%int#∱#'ylcty#⌭!" +
  "&dArr#⇓#%Har#⥥#'agger#†$&leth#ℸ$$rr#↓$$sh#‐&#v#⊣#(bkarow#⤏$%lac#˝#'caron#ď$#y#д##d#ⅆ$'ag" +
  "ger#‡%$rr#⇊$'otseq#⩷#$eg#°$%lta#δ$'mptyv#⦱#'fisht#⥿$#r#𝔡#&harl#⇃&#r#⇂#%iam#⋄&%ond#⋄)&sui" +
  "t#♦&#s#♦$#e#¨$'gamma#ϝ$%sin#⋲$#v#÷%%ide#÷()ontimes#⋇%%onx#⋇#%jcy#ђ#'lcorn#⌞%%rop#⌍#'olla" +
  "r#$$$pf#𝕕$#t#˙%$eq#≐'%dot#≑%'minus#∸%&plus#∔%(square#⊡$.ublebarwedge#⌆$)wnarrow#↓&,downa" +
  "rrows#⇊&-harpoonleft#⇃-'right#⇂#)rbkarow#⤐$&corn#⌟%%rop#⌌#%scr#𝒹%#y#ѕ$$ol#⧶$&trok#đ#&tdo" +
  "t#⋱$$ri#▿&#f#▾#&uarr#⇵$%har#⥯#(wangle#⦦#%zcy#џ$(igrarr#⟿!'eDDot#⩷$$ot#≑#'acute#é$&ster#⩮" +
  "#'caron#ě$$ir#≖&#c#ê$&olon#≕$#y#э#%dot#ė##e#ⅇ#&fDot#≒$#r#𝔢##g#⪚$&rave#è$#s#⪖%%dot#⪘##l#⪙" +
  "$(inters#⏧$#l#ℓ$#s#⪕%%dot#⪗#&macr#ē$%pty#∅'%set#∅'#v#∅$$sp# &$13# '#4# #$ng#ŋ$$sp# #&ogo" +
  "n#ę$$pf#𝕖#%par#⋕&$sl#⧣$%lus#⩱$$si#ε&%lon#ε&#v#ϵ#'qcirc#≖%&olon#≕$%sim#≂%)lantgtr#⪖)&less" +
  "#⪕$&uals#=%%est#≟%$iv#≡'$DD#⩸$(vparsl#⧥#&rDot#≓$%arr#⥱#%scr#ℯ$%dot#≐$$im#≂#$ta#η$#h#ð#%u" +
  "ml#ë$$ro#€#%xcl#!$%ist#∃$+pectation#ℰ%+onentiale#ⅇ!/fallingdotseq#≒#$cy#ф#'emale#♀#'fili" +
  "g#ﬃ$%lig#ﬀ%%lig#ﬄ$#r#𝔣#&ilig#ﬁ#&jlig$fj#%lat#♭$%lig#ﬂ$%tns#▱#%nof#ƒ#%opf#𝕗$&rall#∀%#k#⋔&" +
  "#v#⫙#)partint#⨍#'rac12#½'#3#⅓'#4#¼'#5#⅕'#6#⅙'#8#⅛&$23#⅔'#5#⅖&$34#¾'#5#⅗'#8#⅜&$45#⅘&$56#⅚" +
  "'#8#⅝&$78#⅞%$sl#⁄$%own#⌢#%scr#𝒻!$gE#≧$#l#⪌#'acute#ǵ$%mma#γ'#d#ϝ$#p#⪆#'breve#ğ#&circ#ĝ$#y" +
  "#г#%dot#ġ##e#≥$#l#⋛$#q#≥%#q#≧%'slant#⩾$#s#⩾%$cc#⪩%%dot#⪀(#o#⪂)#l#⪄%#l$⋛︀&$es#⪔#$fr#𝔤##g#" +
  "≫$#g#⋙#&imel#ℷ#%jcy#ѓ##l#≷$#E#⪒$#a#⪥$#j#⪤#$nE#≩$$ap#⪊&&prox#⪊$#e#⪈%#q#⪈&#q#≩$%sim#⋧#%opf" +
  "#𝕘#&rave#`#%scr#ℊ$$im#≳&#e#⪎&#l#⪐##t#>$$cc#⪧%$ir#⩺$%dot#⋗$&lPar#⦕$'quest#⩼$)rapprox#⪆&$r" +
  "r#⥸%%dot#⋗%(eqless#⋛''qless#⪌%&less#≷%%sim#≳#*vertneqq$≩︀$$nE$≩︀!&hArr#⇔#'airsp# $$lf#½$" +
  "&milt#ℋ$&rdcy#ъ%#r#↔&%cir#⥈&#w#↭#%bar#ℏ#&circ#ĥ#'earts#♥(%uit#♥$&llip#…$&rcon#⊹#$fr#𝔥#)k" +
  "searow#⤥%'warow#⤦#&oarr#⇿$&mtht#∻$-okleftarrow#↩&,rightarrow#↪$$pf#𝕙$&rbar#―#%scr#𝒽$&las" +
  "h#ℏ$&trok#ħ#'ybull#⁃$&phen#‐!(iacute#í##c#⁣$%irc#î$#y#и#%ecy#е$%xcl#¡#$ff#⇔$#r#𝔦#'grave#" +
  "ì##i#ⅈ$&iint#⨌%$nt#∭$&nfin#⧜$%ota#℩#&jlig#ĳ#&macr#ī%$ge#ℑ&&line#ℐ&&part#ℑ%$th#ı$$of#⊷$%p" +
  "ed#Ƶ##n#∈$&care#℅$%fin#∞'%tie#⧝$&odot#ı$#t#∫%%cal#⊺%'egers#ℤ&&rcal#⊺%'larhk#⨗%&prod#⨼#%o" +
  "cy#ё$%gon#į$$pf#𝕚$$ta#ι#&prod#⨼#'quest#¿#%scr#𝒾$$in#∈&#E#⋹&%dot#⋵&#s#⋴'#v#⋳&#v#∈##t#⁢$&i" +
  "lde#ĩ#&ukcy#і$$ml#ï!'jcirc#ĵ$#y#й#$fr#𝔧#&math#ȷ#%opf#𝕛#%scr#𝒿$&ercy#ј#&ukcy#є!'kappa#κ'#" +
  "v#ϰ#'cedil#ķ$#y#к#$fr#𝔨#'green#ĸ#%hcy#х#%jcy#ќ#%opf#𝕜#%scr#𝓀!'lAarr#⇚$$rr#⇐$&tail#⤛#&Bar" +
  "r#⤎##E#≦$#g#⪋#%Har#⥢#'acute#ĺ$(emptyv#⦴$&gran#ℒ$&mbda#λ$$ng#⟨&#d#⦑&$le#⟨$#p#⪅$%quo#«$$rr" +
  "#←&#b#⇤'$fs#⤟&$fs#⤝&$hk#↩&$lp#↫&$pl#⤹&%sim#⥳&$tl#↢$#t#⪫%%ail#⤙%#e#⪭&#s$⪭︀#&barr#⤌$%brk#❲" +
  "$&race#{'#k#[%$ke#⦋&%sld#⦏(#u#⦍#'caron#ľ$&edil#ļ%$il#⌈$$ub#{$#y#л#%dca#⤶$%quo#“'#r#„$'rd" +
  "har#⥧%'ushar#⥋$$sh#↲##e#≤$)ftarrow#←+&tail#↢&-harpoondown#↽-$up#↼&,leftarrows#⇇&,rightar" +
  "row#↔0#s#⇆+*harpoons#⇋+,squigarrow#↭&,threetimes#⋋$#g#⋚$#q#≤%#q#≦%'slant#⩽$#s#⩽%$cc#⪨%%d" +
  "ot#⩿(#o#⪁)#r#⪃%#g$⋚︀&$es#⪓%)sapprox#⪅&%dot#⋖&'eqgtr#⋚(&qgtr#⪋&%gtr#≶&%sim#≲#'fisht#⥼$&lo" +
  "or#⌊$#r#𝔩##g#≶$#E#⪑#&hard#↽&#u#↼'#l#⥪$%blk#▄#%jcy#љ##l#≪$%arr#⇇$(corner#⌞$&hard#⥫$%tri#◺" +
  "#'midot#ŀ$&oust#⎰(&ache#⎰#$nE#≨$$ap#⪉&&prox#⪉$#e#⪇%#q#⪇&#q#≨$%sim#⋦#&oang#⟬%$rr#⇽$%brk#⟦" +
  "$-ngleftarrow#⟵*,rightarrow#⟷&(mapsto#⟼&,rightarrow#⟶$-oparrowleft#↫+'right#↬$%par#⦅%#f#" +
  "𝕝%%lus#⨭$'times#⨴$&wast#∗%%bar#_$#z#◊%&enge#◊%#f#⧫#%par#(&$lt#⦓#&rarr#⇆$(corner#⌟$%har#⇋" +
  "'#d#⥭$#m#‎$%tri#⊿#'saquo#‹$$cr#𝓁$#h#↰$$im#≲&#e#⪍&#g#⪏$$qb#[%$uo#‘'#r#‚$&trok#ł##t#<$$cc#" +
  "⪦%$ir#⩹$%dot#⋖$&hree#⋋$&imes#⋉$&larr#⥶$'quest#⩻$&rPar#⦖%#i#◃&#e#⊴&#f#◂#)urdshar#⥊%&uhar#" +
  "⥦#*vertneqq$≨︀$$nE$≨︀!'mDDot#∺#%acr#¯$$le#♂%#t#✠&%ese#✠$#p#↦%%sto#↦(&down#↧(&left#↤($up#" +
  "↥$&rker#▮#'comma#⨩$#y#м#&dash#—#.easuredangle#∡#$fr#𝔪#$ho#℧#&icro#µ$#d#∣%%ast#*%%cir#⫰%%" +
  "dot#·$%nus#−'#b#⊟'#d#∸(#u#⨪#%lcp#⫛$$dr#…#'nplus#∓#'odels#⊧$$pf#𝕞##p#∓#%scr#𝓂$&tpos#∾##u#" +
  "μ$(ltimap#⊸$%map#⊸!%nGg$⋙̸$#t$≫⃒%#v$≫̸#+Leftarrow#⇍',rightarrow#⇎$#l$⋘̸$#t$≪⃒%#v$≪̸#,Rig" +
  "htarrow#⇏#'VDash#⊯$&dash#⊮#&abla#∇$&cute#ń$$ng$∠⃒$#p#≉%#E$⩰̸%$id$≋̸%$os#ŉ%&prox#≉$%tur#♮" +
  "'$al#♮)#s#ℕ#%bsp# $%ump$≎̸'#e$≏̸#%cap#⩃%%ron#ň$&edil#ņ$%ong#≇'%dot$⩭̸$$up#⩂$#y#н#&dash#–" +
  "##e#≠$%Arr#⇗$&arhk#⤤&#r#↗'$ow#↗$%dot$≐̸$&quiv#≢$&sear#⤨%$im$≂̸$&xist#∄(#s#∄#$fr#𝔫#$gE$≧̸" +
  "$#e#≱%#q#≱&#q$≧̸&'slant$⩾̸%#s$⩾̸$%sim#≵$#t#≯%#r#≯#&hArr#⇎$%arr#↮$%par#⫲##i#∋$#s#⋼%#d#⋺$#" +
  "v#∋#%jcy#њ#&lArr#⇍$#E$≦̸$%arr#↚$$dr#‥$#e#≰%)ftarrow#↚',rightarrow#↮%#q#≰&#q$≦̸&'slant$⩽̸" +
  "%#s$⩽̸&#s#≮$%sim#≴$#t#≮%$ri#⋪'#e#⋬#%mid#∤#%opf#𝕟$#t#¬%$in#∉'#E$⋹̸'%dot$⋵̸'$va#∉(#b#⋷(#c#" +
  "⋶%$ni#∌'$va#∌(#b#⋾(#c#⋽#%par#∦&'allel#∦&$sl$⫽⃥&#t$∂̸$'olint#⨔$#r#⊀%%cue#⋠%#e$⪯̸&#c#⊀'$eq" +
  "$⪯̸#&rArr#⇏$%arr#↛'#c$⤳̸'#w$↝̸$+ightarrow#↛$%tri#⋫'#e#⋭#$sc#⊁%%cue#⋡%#e$⪰̸%#r#𝓃$)hortmid" +
  "#∤(*parallel#∦$$im#≁&#e#≄'#q#≄$%mid#∤$%par#∦$'qsube#⋢'$pe#⋣$$ub#⊄&#E$⫅̸&#e#⊈&%set$⊂⃒)$eq" +
  "#⊈+#q$⫅̸%$cc#⊁'$eq$⪰̸%#p#⊅&#E$⫆̸&#e#⊉&%set$⊃⃒)$eq#⊉+#q$⫆̸#%tgl#≹$&ilde#ñ$$lg#≸$-rianglel" +
  "eft#⋪/$eq#⋬+'right#⋫0$eq#⋭##u#ν$#m##%%ero#№%$sp# #'vDash#⊭$&Harr#⤄$$ap$≍⃒$&dash#⊬$$ge$≥⃒" +
  "%#t$>⃒$'infin#⧞$&lArr#⤂%#e$≤⃒%#t$<⃒&%rie$⊴⃒$&rArr#⤃%&trie$⊵⃒$%sim$∼⃒#&wArr#⇖$&arhk#⤣&#r#" +
  "↖'$ow#↖$&near#⤧!$oS#Ⓢ#'acute#ó$$st#⊛#%cir#⊚&#c#ô$#y#о#&dash#⊝$&blac#ő$$iv#⨸$$ot#⊙$&sold#" +
  "⦼#&elig#œ#&fcir#⦿$#r#𝔬#%gon#˛$&rave#ò$#t#⧁#&hbar#⦵$#m#Ω#%int#∮#&larr#↺$%cir#⦾%&ross#⦻$%i" +
  "ne#‾$#t#⧀#&macr#ō$%ega#ω$'icron#ο%#d#⦶%%nus#⊖#%opf#𝕠#%par#⦷$%erp#⦹$%lus#⊕##r#∨$%arr#↻$#d" +
  "#⩝%$er#ℴ'$of#ℴ%#f#ª%#m#º$&igof#⊶$$or#⩖$'slope#⩗$#v#⩛#%scr#ℴ$&lash#ø$$ol#⊘#'tilde#õ%%mes#" +
  "⊗($as#⨶#%uml#ö#&vbar#⌽!%par#∥%#a#¶&&llel#∥%%sim#⫳&#l#⫽%#t#∂#$cy#п#'ercnt#%%%iod#.%%mil#‰" +
  "%#p#⊥%&tenk#‱#$fr#𝔭#$hi#φ%#v#ϕ$&mmat#ℳ$%one#☎##i#π$)tchfork#⋔$#v#ϖ#'lanck#ℏ(#h#ℎ&$kv#ℏ$$" +
  "us#+&&acir#⨣&#b#⊞&%cir#⨢&$do#∔'#u#⨥&#e#⩲&$mn#±&%sim#⨦&%two#⨧##m#±#)ointint#⨕$$pf#𝕡$%und#" +
  "£##r#≺$#E#⪳$$ap#⪷$%cue#≼$#e#⪯%#c#≺&(approx#⪷&)curlyeq#≼&$eq#⪯&)napprox#⪹'%eqq#⪵'%sim#⋨&%" +
  "sim#≾$%ime#′'#s#ℙ$$nE#⪵%$ap#⪹%%sim#⋨$$od#∏%'falar#⌮&&line#⌒&&surf#⌓%#p#∝&$to#∝$%sim#≾$&u" +
  "rel#⊰#%scr#𝓅$#i#ψ#'uncsp# !%qfr#𝔮#%int#⨌#%opf#𝕢#'prime#⁗#%scr#𝓆#,uaternions#ℍ&%int#⨖$%es" +
  "t#?'$eq#≟$$ot#\"!'rAarr#⇛$$rr#⇒$&tail#⤜#&Barr#⤏#%Har#⥤#%ace$∽̱%%ute#ŕ$%dic#√$(emptyv#⦳$$n" +
  "g#⟩&#d#⦒&#e#⦥&$le#⟩$%quo#»$$rr#→&$ap#⥵&#b#⇥'$fs#⤠&#c#⤳&$fs#⤞&$hk#↪&$lp#↬&$pl#⥅&%sim#⥴&$t" +
  "l#↣&#w#↝$&tail#⤚%$io#∶'&nals#ℚ#&barr#⤍$%brk#❳$&race#}'#k#]%$ke#⦌&%sld#⦎(#u#⦐#'caron#ř$&e" +
  "dil#ŗ%$il#⌉$$ub#}$#y#р#%dca#⤷$'ldhar#⥩$%quo#”'#r#”$$sh#↳#%eal#ℜ&%ine#ℛ&&part#ℜ&#s#ℝ$$ct#" +
  "▭$#g#®#'fisht#⥽$&loor#⌋$#r#𝔯#&hard#⇁&#u#⇀'#l#⥬$#o#ρ%#v#ϱ#+ightarrow#→,&tail#↣'-harpoondo" +
  "wn#⇁.$up#⇀',leftarrows#⇄+*harpoons#⇌'-rightarrows#⇉',squigarrow#↝',threetimes#⋌$$ng#˚$,s" +
  "ingdotseq#≓#&larr#⇄$%har#⇌$#m#‏#'moust#⎱(&ache#⎱#&nmid#⫮#&oang#⟭%$rr#⇾$%brk#⟧$%par#⦆%#f#" +
  "𝕣%%lus#⨮$'times#⨵#%par#)&$gt#⦔$(polint#⨒#&rarr#⇉#'saquo#›$$cr#𝓇$#h#↱$$qb#]%$uo#’'#r#’#'t" +
  "hree#⋌$&imes#⋊$$ri#▹&#e#⊵&#f#▸&&ltri#⧎#(uluhar#⥨##x#℞!(sacute#ś#&bquo#‚##c#≻$#E#⪴$$ap#⪸%" +
  "%ron#š$%cue#≽$#e#⪰%%dil#ş$%irc#ŝ$$nE#⪶%$ap#⪺%%sim#⋩$(polint#⨓$%sim#≿$#y#с#%dot#⋅&#b#⊡&#e" +
  "#⩦#&eArr#⇘$&arhk#⤥&#r#↘'$ow#↘$$ct#§$$mi#;$&swar#⤩$(tminus#∖&#n#∖$$xt#✶#$fr#𝔰%%own#⌢#&har" +
  "p#♯$&chcy#щ%#y#ш$(ortmid#∣'*parallel#∥$#y#­#&igma#σ'#f#ς'#v#ς$#m#∼%%dot#⩪%#e#≃&#q#≃%#g#⪞" +
  "&#E#⪠%#l#⪝&#E#⪟%$ne#≆%&plus#⨤%&rarr#⥲#&larr#←#.mallsetminus#∖%%shp#⨳$(eparsl#⧤$$id#∣%$le" +
  "#⌣$#t#⪪%#e#⪬&#s$⪬︀#'oftcy#ь$#l#/%#b#⧄&$ar#⌿$$pf#𝕤#'pades#♠(%uit#♠%#r#∥#&qcap#⊓'#s$⊓︀%$up" +
  "#⊔'#s$⊔︀$%sub#⊏'#e#⊑'%set#⊏*$eq#⊑&#p#⊐'#e#⊒'%set#⊐*$eq#⊒$#u#□%%are#□'#f#▪%#f#▪#&rarr#→#%" +
  "scr#𝓈$&etmn#∖$&mile#⌣$&tarf#⋆#%tar#☆&#f#★$/raightepsilon#ϵ*%phi#ϕ%$ns#¯#$ub#⊂%#E#⫅%%dot#" +
  "⪽%#e#⊆&%dot#⫃%&mult#⫁%$nE#⫋&#e#⊊%&plus#⪿%&rarr#⥹%%set#⊂($eq#⊆*#q#⫅(%neq#⊊+#q#⫋&$im#⫇&$ub" +
  "#⫕'#p#⫓$$cc#≻&(approx#⪸&)curlyeq#≽&$eq#⪰&)napprox#⪺'%eqq#⪶'%sim#⋩&%sim#≿$#m#∑$$ng#♪$#p#⊃" +
  "%#1#¹%#2#²%#3#³%#E#⫆%%dot#⪾&%sub#⫘%#e#⊇&%dot#⫄%&hsol#⟉'$ub#⫗%&larr#⥻%&mult#⫂%$nE#⫌&#e#⊋%" +
  "&plus#⫀%%set#⊃($eq#⊇*#q#⫆(%neq#⊋+#q#⫌&$im#⫈&$ub#⫔'#p#⫖#&wArr#⇙$&arhk#⤦&#r#↙'$ow#↙$&nwar#" +
  "⤪#&zlig#ß!(target#⌖$#u#τ#%brk#⎴#'caron#ť$&edil#ţ$#y#т#%dot#⃛#'elrec#⌕#$fr#𝔱#'here4#∴'&fo" +
  "re#∴%$ta#θ'%sym#ϑ'#v#ϑ$+ickapprox#≈'%sim#∼%%nsp# $%kap#≈%%sim#∼$%orn#þ#&ilde#˜$%mes#×'#b" +
  "#⊠($ar#⨱'#d#⨰$$nt#∭#%oea#⤨$#p#⊤%%bot#⌶%%cir#⫱%#f#𝕥&%ork#⫚$$sa#⤩#'prime#‴#&rade#™$(iangle" +
  "#▵*&down#▿*&left#◃.$eq#⊴*#q#≜*'right#▹/$eq#⊵%%dot#◬%#e#≜%'minus#⨺%&plus#⨹%$sb#⧍%&time#⨻$" +
  "(pezium#⏢#%scr#𝓉%#y#ц$%hcy#ћ$&trok#ŧ#&wixt#≬$0oheadleftarrow#↞),rightarrow#↠!&uArr#⇑#%Ha" +
  "r#⥣#'acute#ú$$rr#↑#&brcy#ў%%eve#ŭ#&circ#û$#y#у#&darr#⇅$&blac#ű$%har#⥮#'fisht#⥾$#r#𝔲#'gra" +
  "ve#ù#&harl#↿&#r#↾$%blk#▀#'lcorn#⌜($er#⌜%%rop#⌏$%tri#◸#&macr#ū$#l#¨#&ogon#ų$$pf#𝕦#(parrow" +
  "#↑$+downarrow#↕$-harpoonleft#↿+'right#↾$%lus#⊎$$si#υ&#h#ϒ&%lon#υ$*uparrows#⇈#'rcorn#⌝($e" +
  "r#⌝%%rop#⌎$%ing#ů$%tri#◹#%scr#𝓊#&tdot#⋰$&ilde#ũ$$ri#▵&#f#▴#&uarr#⇈$$ml#ü#(wangle#⦧!&vArr" +
  "#⇕#%Bar#⫨&#v#⫩#&Dash#⊨#'angrt#⦜$*repsilon#ϵ%'kappa#ϰ%)nothing#∅%%phi#ϕ&#i#ϖ&'ropto#∝%#r#" +
  "↕&$ho#ϱ%'sigma#ς&*ubsetneq$⊊︀.#q$⫋︀')psetneq$⊋︀.#q$⫌︀%'theta#ϑ&-riangleleft#⊲-'right#⊳#$" +
  "cy#в#&dash#⊢#$ee#∨%%bar#⊻%$eq#≚$&llip#⋮$&rbar#|%#t#|#$fr#𝔳#&ltri#⊲#&nsub$⊂⃒&#p$⊃⃒#%opf#𝕧" +
  "#&prop#∝#&rtri#⊳#%scr#𝓋$&ubnE$⫋︀'#e$⊊︀%%pnE$⫌︀'#e$⊋︀#(zigzag#⦚!'wcirc#ŵ#'edbar#⩟%$ge#∧'#" +
  "q#≙$&ierp#℘#$fr#𝔴#%opf#𝕨##p#℘##r#≀$&eath#≀#%scr#𝓌!&xcap#⋂$%irc#◯$$up#⋃#&dtri#▽#$fr#𝔵#&hA" +
  "rr#⟺$%arr#⟷##i#ξ#&lArr#⟸$%arr#⟵#%map#⟼#%nis#⋻#&odot#⨀$$pf#𝕩%%lus#⨁$&time#⨂#&rArr#⟹$%arr#" +
  "⟶#%scr#𝓍$&qcup#⨆#'uplus#⨄$%tri#△#%vee#⋁#'wedge#⋀!(yacute#ý%#y#я#&circ#ŷ$#y#ы#$en#¥#$fr#𝔶" +
  "#%icy#ї#%opf#𝕪#%scr#𝓎#%ucy#ю$$ml#ÿ!(zacute#ź#'caron#ž$#y#з#%dot#ż#'eetrf#ℨ$$ta#ζ#$fr#𝔷#%" +
  "hcy#ж#(igrarr#⇝#%opf#𝕫#%scr#𝓏#$wj#‍$$nj#‌",
)

///|
/// Look up a named entity (without `&` and `;`). Returns the
/// replacement characters, or None when the name is not defined.
pub fn lookup_entity(name : String) -> String? {
  // Binary search over the name-sorted table (the old linear
  // scan compared against up to 2,125 names per entity).
  let mut lo = 0
  let mut hi = entity_entries.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let entry = entity_entries[mid]
    // NB: MoonBit's String ordering compares length first, so
    // the table's lexicographic order needs its own comparison.
    let cmp = compare_entity_names(name, entry.0)
    if cmp < 0 {
      hi = mid
    } else if cmp > 0 {
      lo = mid + 1
    } else {
      return Some(entry.1)
    }
  }
  None
}

///|
/// Lexicographic (code-point) comparison of two entity names:
/// negative when `a` sorts before `b`, positive when after.
fn compare_entity_names(a : String, b : String) -> Int32 {
  let ac = a.to_array()
  let bc = b.to_array()
  let n = if ac.length() < bc.length() { ac.length() } else { bc.length() }
  let mut i = 0
  while i < n {
    if ac[i] != bc[i] {
      return ac[i].to_int() - bc[i].to_int()
    }
    i += 1
  }
  ac.length() - bc.length()
}
