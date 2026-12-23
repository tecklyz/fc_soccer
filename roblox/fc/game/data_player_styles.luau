-- Made from src/data/player-styles.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- runs once, after every module has its functions
	return function()
		-- How each built-in player plays: one letter per shirt number 1 to 16, "=" for the same player as in another team (see player-looks.js).
		-- g shot stopper, z sweeper keeper, s speedster, f finisher, l long shots, t target man, p playmaker, d dribbler,
		-- x crosser, k set-piece specialist, w ball winner, a aerial wall, b ball-playing defender, e engine
		Game.STYLE_LIST = "\nRMA: gwkabwfpfsdsdpef\nBAR: zxsbwpfdsddksppf\nMUN: gxsabp=pfldwxwpf\nMCI: zsbpbaspffdwpppe\nARS: gxwabedpfpsawwds\nSAN: gxxaaedeff=bxkpf\nJUV: gewwwl=efklbxwkl\nNAS: gsxbap=wdsswxeel\nMIA: gsxww=ee==sa=epf\nINT: gsxawwdeflfbxke=\nMIL: gswbwefwfpsws=sf\nATM: gxwawpfesddawwsf\nTEC: ================\nESP: g=========s=xp=t\nFRA: zwx=ww===d=b==wt\nENG: g==a=bklfe==xl==\nPOR: gxswww==l===xppf\nGER: zxkbbpe=fltbxldf\nITA: =====w=efdl==p=t\nNED: zexa=pd=====bdl=\nBEL: =xb=bp=ltd=awdtf\nCRO: gxx=a=ldf=xwsdpt\nDEN: =xebbwdespsbxdkf\nSUI: g=kwbeswtldbxelf\nAUT: gexkbwtwflpaxwlf\nNOR: gelbwefp==daxeet\nSWE: gxxbakfpdtdasdsf\nPOL: gxwaawskfssbxppf\nUKR: gxwbbw=ltdsb=pdf\nTUR: gwdaapppt=dwxdlf\nSRB: gak=awpwtdxwxtlf\nHUN: gxsawpswpllwkext\nCZE: gxxwwddltp=awtdf\nGRE: gexwakeetldswlwf\nSCO: gsxabwfefpdaxlpf\nWAL: gwbaapewfesaxkst\nROU: gxbawwdkfpdwxlpt\nARG: g=wa=pdpl==wepkf\nBRA: z==ab===fd=b=pkf\nURU: gw=sapf==ls=xdwk\nCOL: zesbaede=pdsswld\nECU: gswawwdwtdsaxsef\nCHI: gxxbaedetpfwxkpf\nPAR: gkwwawtefsdawwwt\nPER: gsxwwwkptddalekf\nMAR: gsbabwxdtddaxbet\nSEN: gxsabwdef=swxeaf\nEGY: gexabwspfsswxpdt\nNGA: gxwawwdpsddalppf\nCIV: gxxswesetdtsxwet\nCMR: gxwwwese=tsbxwpf\nALG: gdxbbpdefpdadppt\nJPN: gesbwwplfkdabdpf\nKOR: gsxabpfpfdsbxeef\nIRN: zsxaawddftdwxlpt\nAUS: gwxaaksptdxaxtlf\nKSA: gsswspfefdf=xdwf\nUSA: gxsabwsefdsbappl\nMEX: gxsbwwtkfdsalepf\nCAN: gwswawdetfsaspel\nCRC: gxxabedptpsaxwpd\nLIV: =x==ap=====w====\nCHE: ======d=l===w=ek\nTOT: ==s==d=d=p==s=pf\nNEW: gkaa=pewlddbxel=\nBAY: g=====de========\nBVB: g=xb=wdp==sax===\nLEV: zska==ewfdtb=e=t\nRBL: =xk=swdetps====s\nSGE: gs=b=b=w==pa=k=f\nPSG: g=w====p========\nOLM: zx=bww=elkd=wpd=\nASM: gs===ws===paxwp=\nLYO: gw=bbldk=dlawe=f\nLIL: zx=a=wdp====ww=l\nNAP: ze=wapsl=dd=x===\nROM: ==xba=lp=p==selt\nATA: geebww=edp=wxelt\nLAZ: gswb=wde=pdae==f\nBEN: =e=aalsp=d======\nFCP: gx=a==de====w==t\nSCP: =x=abw=f==daw=pf\nAJA: =s=abedp===b====\nPSV: g====w=pte=bdpe=\nFEY: gbxabwekf=dwxpe=\nGAL: =sw=wwskf=d=xw==\nFEN: gx==a==e=k=w=lw=\nCEL: g===aw=ws=dwx=et\n"
		-- Players known for one move. Everyone else gets a move that fits his playstyle.
		Game.MOVE_LIST = JS.ordered({
			stepover = "C. Ronaldo, Ronaldo, Robinho, Figo, Mbappé, Vinícius Jr., Nani, Ribéry, Okocha, Coman, Overmars, Bale, Pedro Gonçalves",
			roulette = "Zidane, Maradona, Thiago, Nasri, Prosinečki, Hagi, Payet, Boufal, Verratti",
			elastico = "Ronaldinho, Ibrahimović, Neymar, Jadon Sancho, Quaresma, Ziyech, Neres, Romário",
			ballroll = "Iniesta, M. Laudrup, Messi, Xavi, Pedri, Riquelme, Pogba, Valderrama, Kroos, Busquets",
			heel = "Eden Hazard, Kaká, Mané, Mitoma, Henry, Eto'o, Alphonso Davies, Rafael Leão, Sócrates",
			fake = "Cruyff, Robben, Mahrez, Mohamed Salah, Kvaratskhelia, Bergkamp, Giggs, Saka, Di María, Suárez, Son Heung-min, Lewandowski, Harry Kane",
		}, { "stepover", "roulette", "elastico", "ballroll", "heel", "fake" })
	end
end
