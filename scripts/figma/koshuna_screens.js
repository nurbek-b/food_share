const createdNodeIds = [];
const page = figma.currentPage;
const existingBoard = page.findOne(n => n.type === 'FRAME' && n.name === 'Koshuna Mobile App / RU');
if (existingBoard) {
  await existingBoard.screenshot({scale:0.4});
  return {status:'already_exists', rootNodeId:existingBoard.id, createdNodeIds:[]};
}

const [allVars, textStyles, effectStyles, logo, button, input, chipSet, foodCard, marker, navSet, avatar] = await Promise.all([
  figma.variables.getLocalVariablesAsync(),
  figma.getLocalTextStylesAsync(),
  figma.getLocalEffectStylesAsync(),
  figma.getNodeByIdAsync('4724:4'),
  figma.getNodeByIdAsync('4724:11'),
  figma.getNodeByIdAsync('4724:13'),
  figma.getNodeByIdAsync('4724:20'),
  figma.getNodeByIdAsync('4724:21'),
  figma.getNodeByIdAsync('4724:40'),
  figma.getNodeByIdAsync('4724:83'),
  figma.getNodeByIdAsync('4724:9'),
]);
const V=Object.fromEntries(allVars.map(v=>[v.name,v]));
const TS=Object.fromEntries(textStyles.map(s=>[s.name,s]));
const shadow=effectStyles.find(s=>s.name==='Koshuna/Card');
await Promise.all(['Regular','SemiBold','Bold'].map(style=>figma.loadFontAsync({family:'Roboto',style})));

function paint(name){return figma.variables.setBoundVariableForPaint({type:'SOLID',color:{r:0,g:0,b:0}},'color',V[name]);}
function fill(node,name){node.fills=[paint(name)];}
function stroke(node,name,weight=1){node.strokes=[paint(name)];node.strokeWeight=weight;}
function radius(node,name){node.setBoundVariable('topLeftRadius',V[name]);node.setBoundVariable('topRightRadius',V[name]);node.setBoundVariable('bottomLeftRadius',V[name]);node.setBoundVariable('bottomRightRadius',V[name]);}
function txt(chars,styleName,color='color/text/primary',name='Text'){
  const t=figma.createText();createdNodeIds.push(t.id);t.name=name;t.fontName={family:'Roboto',style:'Regular'};t.characters=chars;t.textStyleId=TS[styleName].id;t.fills=[paint(color)];return t;
}
function al(direction,name){const n=figma.createAutoLayout(direction);createdNodeIds.push(n.id);n.name=name;n.fills=[];return n;}
function rect(name,w,h,color,radiusName){const n=figma.createRectangle();createdNodeIds.push(n.id);n.name=name;n.resize(w,h);fill(n,color);if(radiusName)radius(n,radiusName);return n;}
function inst(comp,name){const n=comp.createInstance();createdNodeIds.push(n.id);if(name)n.name=name;return n;}
function nav(active){const variant=navSet.children.find(c=>c.name===`Active=${active}`);return inst(variant,`Bottom Navigation / ${active}`);}
function chip(selected,label){const variant=chipSet.children.find(c=>c.name===`Selected=${selected?'True':'False'}`);const n=inst(variant,`Chip / ${label}`);n.setProperties({'Label#4724:4':label});return n;}
function inputField(label,value,name){const n=inst(input,name||`Input / ${label}`);n.setProperties({'Label#4724:2':label,'Value#4724:3':value});return n;}
function primaryButton(label,name){const n=inst(button,name||`Button / ${label}`);n.setProperties({'Label#4724:1':label});return n;}
function food(props,name){const n=inst(foodCard,name||`Food / ${props.title}`);n.setProperties({
  'Seller#4724:7':props.seller,'Distance#4724:8':props.distance,'Title#4724:9':props.title,
  'Availability#4724:10':props.availability,'Price#4724:11':props.price,
});return n;}
function screenLabel(label){return txt(label,'Koshuna/Label','color/text/secondary','Screen label');}
function phone(name){const n=al('VERTICAL',name);n.resize(390,844);n.layoutSizingHorizontal='FIXED';n.layoutSizingVertical='FIXED';n.primaryAxisSizingMode='FIXED';n.counterAxisSizingMode='FIXED';fill(n,'color/bg/app');radius(n,'radius/xl');n.clipsContent=true;if(shadow)n.effectStyleId=shadow.id;return n;}
function statusRow(light){const row=al('HORIZONTAL','Status bar');row.resize(342,20);row.layoutSizingHorizontal='FIXED';row.counterAxisSizingMode='FIXED';row.primaryAxisAlignItems='SPACE_BETWEEN';row.counterAxisAlignItems='CENTER';const c=light?'color/text/inverse':'color/text/primary';row.appendChild(txt('9:41','Koshuna/Caption',c,'Time'));row.appendChild(txt('●  ◼  ▰','Koshuna/Caption',c,'System status'));return row;}
function header(title,subtitle){const h=al('VERTICAL','App header');h.resize(390,104);h.layoutSizingHorizontal='FIXED';h.layoutSizingVertical='FIXED';h.primaryAxisSizingMode='FIXED';h.counterAxisSizingMode='FIXED';h.paddingTop=12;h.paddingBottom=14;h.paddingLeft=24;h.paddingRight=24;h.itemSpacing=8;fill(h,'color/brand/primary');h.appendChild(statusRow(true));const copy=al('VERTICAL','Header copy');copy.itemSpacing=0;copy.appendChild(txt(title,'Koshuna/Headline','color/text/inverse','Title'));if(subtitle)copy.appendChild(txt(subtitle,'Koshuna/Caption','color/text/inverse','Subtitle'));h.appendChild(copy);return h;}
function screenColumn(label,phoneNode){const col=al('VERTICAL',`Column / ${label}`);col.itemSpacing=12;col.appendChild(screenLabel(label));col.appendChild(phoneNode);return col;}
function rowTile(title,subtitle,trailing){const r=al('HORIZONTAL',`Row / ${title}`);r.resize(326,58);r.layoutSizingHorizontal='FIXED';r.layoutSizingVertical='FIXED';r.primaryAxisAlignItems='SPACE_BETWEEN';r.counterAxisAlignItems='CENTER';r.paddingLeft=14;r.paddingRight=14;fill(r,'color/bg/surface');radius(r,'radius/md');const copy=al('VERTICAL','Copy');copy.itemSpacing=0;copy.appendChild(txt(title,'Koshuna/Body Medium','color/text/primary','Title'));if(subtitle)copy.appendChild(txt(subtitle,'Koshuna/Caption','color/text/secondary','Subtitle'));r.appendChild(copy);r.appendChild(txt(trailing||'›','Koshuna/Title Medium','color/brand/primary','Trailing'));return r;}

// Review board wrapper.
const board=al('VERTICAL','Koshuna Mobile App / RU');board.x=80;board.y=80;board.resize(2230,100);board.layoutSizingHorizontal='FIXED';board.primaryAxisSizingMode='AUTO';board.counterAxisSizingMode='FIXED';board.paddingTop=40;board.paddingBottom=48;board.paddingLeft=40;board.paddingRight=40;board.itemSpacing=32;fill(board,'color/bg/surface');radius(board,'radius/xl');page.appendChild(board);
const boardHead=al('HORIZONTAL','Board header');boardHead.resize(2150,84);boardHead.layoutSizingHorizontal='FIXED';boardHead.layoutSizingVertical='FIXED';boardHead.counterAxisAlignItems='CENTER';boardHead.itemSpacing=18;
const brandLogo=inst(logo,'Koshuna logo');brandLogo.resize(72,72);boardHead.appendChild(brandLogo);
const boardCopy=al('VERTICAL','Board copy');boardCopy.itemSpacing=4;boardCopy.appendChild(txt('Koshuna — помощь по-соседски','Koshuna/Headline','color/brand/primary','Board title'));boardCopy.appendChild(txt('Мобильное приложение для обмена домашней едой · русский язык по умолчанию','Koshuna/Body Medium','color/text/secondary','Board subtitle'));boardHead.appendChild(boardCopy);board.appendChild(boardHead);
const screens=al('HORIZONTAL','Screens');screens.itemSpacing=32;board.appendChild(screens);

// 1. Login.
const login=phone('01 · Вход');login.paddingTop=28;login.paddingBottom=28;login.paddingLeft=32;login.paddingRight=32;login.itemSpacing=16;login.primaryAxisAlignItems='CENTER';login.counterAxisAlignItems='CENTER';
login.appendChild(statusRow(false));
const loginSpacer=rect('Top space',1,46,'color/bg/app');login.appendChild(loginSpacer);
const loginLogo=inst(logo,'Koshuna logo');loginLogo.resize(88,88);login.appendChild(loginLogo);
login.appendChild(txt('Koshuna','Koshuna/Headline','color/brand/primary','App name'));
const tagline=txt('Домашняя еда от ваших соседей.','Koshuna/Body Medium','color/text/secondary','Tagline');tagline.textAlignHorizontal='CENTER';login.appendChild(tagline);
const loginInput=inputField('Номер телефона','+996 555 555 555','Phone input');loginInput.resize(326,64);login.appendChild(loginInput);
login.appendChild(primaryButton('Отправить код','Send code'));
const divider=al('HORIZONTAL','Divider');divider.resize(326,20);divider.layoutSizingHorizontal='FIXED';divider.counterAxisSizingMode='FIXED';divider.counterAxisAlignItems='CENTER';divider.itemSpacing=10;const dl=rect('Line',142,1,'color/border/default');const dr=rect('Line',142,1,'color/border/default');divider.appendChild(dl);divider.appendChild(txt('или','Koshuna/Caption','color/text/secondary','Or'));divider.appendChild(dr);login.appendChild(divider);
const google=rowTile('Продолжить с Google',null,'G');google.primaryAxisAlignItems='CENTER';login.appendChild(google);
const apple=rowTile('Продолжить с Apple',null,'●');apple.primaryAxisAlignItems='CENTER';login.appendChild(apple);
login.appendChild(txt('Продолжая, вы соглашаетесь с правилами сообщества','Koshuna/Caption','color/text/secondary','Legal'));
screens.appendChild(screenColumn('01 · Вход',login));

// 2. Feed.
const feed=phone('02 · Лента');feed.appendChild(header('Koshuna','Бишкек · ваш дом'));
const feedBody=al('VERTICAL','Feed content');feedBody.resize(390,100);feed.appendChild(feedBody);feedBody.layoutSizingHorizontal='FILL';feedBody.layoutGrow=1;feedBody.paddingTop=16;feedBody.paddingBottom=14;feedBody.paddingLeft=16;feedBody.paddingRight=16;feedBody.itemSpacing=14;fill(feedBody,'color/bg/app');
const nearby=al('HORIZONTAL','Nearby title');nearby.resize(358,32);nearby.layoutSizingHorizontal='FIXED';nearby.counterAxisSizingMode='FIXED';nearby.primaryAxisAlignItems='SPACE_BETWEEN';nearby.counterAxisAlignItems='CENTER';nearby.appendChild(txt('Рядом с вами','Koshuna/Title Large','color/text/primary','Title'));nearby.appendChild(txt('2,5 км','Koshuna/Caption','color/brand/primary','Radius'));feedBody.appendChild(nearby);
const chips=al('HORIZONTAL','Filters');chips.itemSpacing=8;chips.appendChild(chip(true,'Все'));chips.appendChild(chip(false,'Основные'));chips.appendChild(chip(false,'Десерты'));feedBody.appendChild(chips);
feedBody.appendChild(food({seller:'Айжан, кв. 24',distance:'в вашем доме · 5 мин',title:'Домашний плов',availability:'Осталось 3 порции',price:'180 сом'},'Food card / Plov'));
const nextHint=rowTile('Свежие боорсоки','соседний дом · 8 мин','120 сом');feedBody.appendChild(nextHint);
feed.appendChild(nav('Feed'));screens.appendChild(screenColumn('02 · Лента',feed));

// 3. Map.
const mapScreen=phone('03 · Карта');mapScreen.appendChild(header('Рядом','Доступные блюда на карте'));
const mapCanvas=figma.createFrame();createdNodeIds.push(mapCanvas.id);mapCanvas.name='Map canvas';mapCanvas.resize(390,100);mapScreen.appendChild(mapCanvas);mapCanvas.layoutSizingHorizontal='FILL';mapCanvas.layoutGrow=1;fill(mapCanvas,'color/bg/subtle');
const roads=[['Road 1',-30,110,470,16,-12],['Road 2',40,250,420,14,8],['Road 3',185,-20,14,700,0]];
for(const [name,x,y,w,h,rotation] of roads){const rd=rect(name,w,h,'color/bg/surface','radius/full');rd.x=x;rd.y=y;rd.rotation=rotation;mapCanvas.appendChild(rd);}
const blocks=[[24,40,112,72],[238,54,122,88],[42,350,132,96],[224,376,128,82]];
blocks.forEach((b,i)=>{const bl=rect(`Building ${i+1}`,b[2],b[3],'color/bg/surface','radius/md');bl.x=b[0];bl.y=b[1];mapCanvas.appendChild(bl);});
const markerPositions=[[74,142,'180'],[256,168,'120'],[168,304,'90']];
for(const [x,y,p] of markerPositions){const m=inst(marker,`Marker / ${p}`);m.setProperties({'Price#4724:12':p});m.x=x;m.y=y;mapCanvas.appendChild(m);}
const locationDot=figma.createEllipse();createdNodeIds.push(locationDot.id);locationDot.name='Current location';locationDot.resize(18,18);fill(locationDot,'color/brand/primary');stroke(locationDot,'color/bg/surface',4);locationDot.x=186;locationDot.y=242;mapCanvas.appendChild(locationDot);
const mapSheet=al('VERTICAL','Nearby preview');mapSheet.resize(358,176);mapSheet.layoutSizingHorizontal='FIXED';mapSheet.layoutSizingVertical='FIXED';mapSheet.paddingTop=16;mapSheet.paddingBottom=16;mapSheet.paddingLeft=16;mapSheet.paddingRight=16;mapSheet.itemSpacing=10;fill(mapSheet,'color/bg/surface');radius(mapSheet,'radius/lg');if(shadow)mapSheet.effectStyleId=shadow.id;mapSheet.appendChild(txt('Ближе всего','Koshuna/Title Medium','color/text/primary','Title'));mapSheet.appendChild(rowTile('Домашний плов','Айжан · ваш дом','180 сом'));mapSheet.appendChild(txt('Перетащите карту, чтобы увидеть больше','Koshuna/Caption','color/text/secondary','Hint'));mapSheet.x=16;mapSheet.y=514;mapCanvas.appendChild(mapSheet);
mapScreen.appendChild(nav('Map'));screens.appendChild(screenColumn('03 · Карта',mapScreen));

// 4. Create batch.
const create=phone('04 · Новое блюдо');create.appendChild(header('Новое блюдо','Поделитесь с соседями'));
const form=al('VERTICAL','Create form');form.resize(390,100);create.appendChild(form);form.layoutSizingHorizontal='FILL';form.layoutGrow=1;form.paddingTop=16;form.paddingBottom=20;form.paddingLeft=32;form.paddingRight=32;form.itemSpacing=12;fill(form,'color/bg/app');
const upload=al('VERTICAL','Media upload');upload.resize(326,128);upload.layoutSizingHorizontal='FIXED';upload.layoutSizingVertical='FIXED';upload.primaryAxisAlignItems='CENTER';upload.counterAxisAlignItems='CENTER';upload.itemSpacing=5;fill(upload,'color/bg/subtle');stroke(upload,'color/brand/secondary');radius(upload,'radius/lg');upload.appendChild(txt('＋','Koshuna/Headline','color/brand/primary','Add'));upload.appendChild(txt('Добавьте фото или короткое видео','Koshuna/Body Medium','color/brand/primary','Label'));upload.appendChild(txt('Так соседям проще выбрать','Koshuna/Caption','color/text/secondary','Hint'));form.appendChild(upload);
form.appendChild(inputField('Название','Например, домашний плов','Title input'));
form.appendChild(inputField('Описание','Что внутри и когда приготовлено','Description input'));
const formRow=al('HORIZONTAL','Price and quantity');formRow.itemSpacing=8;const priceInput=inputField('Цена','180 сом','Price input');priceInput.resize(159,64);const qtyInput=inputField('Количество','4 порции','Quantity input');qtyInput.resize(159,64);formRow.appendChild(priceInput);formRow.appendChild(qtyInput);form.appendChild(formRow);
form.appendChild(rowTile('Доступно с','Сегодня · 18:30','◷'));
form.appendChild(rowTile('Место встречи','Подъезд 2 · Бишкек','⌖'));
form.appendChild(primaryButton('Опубликовать блюдо','Publish'));
create.appendChild(txt('Безопасность: передавайте заказ в общем месте','Koshuna/Caption','color/text/secondary','Safety note'));screens.appendChild(screenColumn('04 · Новое блюдо',create));

// 5. Profile.
const profile=phone('05 · Профиль');profile.appendChild(header('Профиль','Ваше соседское пространство'));
const profileBody=al('VERTICAL','Profile content');profileBody.resize(390,100);profile.appendChild(profileBody);profileBody.layoutSizingHorizontal='FILL';profileBody.layoutGrow=1;profileBody.paddingTop=22;profileBody.paddingBottom=18;profileBody.paddingLeft=32;profileBody.paddingRight=32;profileBody.itemSpacing=12;fill(profileBody,'color/bg/app');profileBody.counterAxisAlignItems='CENTER';
const bigAvatar=inst(avatar,'Profile avatar');bigAvatar.resize(72,72);bigAvatar.setProperties({'Initials#4724:0':'Н'});profileBody.appendChild(bigAvatar);
profileBody.appendChild(txt('Нурбек','Koshuna/Title Large','color/text/primary','Name'));profileBody.appendChild(txt('Бишкек · сосед с 2026 года','Koshuna/Caption','color/text/secondary','Location'));
const stats=al('HORIZONTAL','Stats');stats.resize(326,76);stats.layoutSizingHorizontal='FIXED';stats.layoutSizingVertical='FIXED';stats.primaryAxisAlignItems='SPACE_AROUND';stats.counterAxisAlignItems='CENTER';fill(stats,'color/bg/subtle');radius(stats,'radius/lg');for(const [n,l] of [['12','заказов'],['4','блюда'],['4,9','рейтинг']]){const s=al('VERTICAL',l);s.itemSpacing=1;s.counterAxisAlignItems='CENTER';s.appendChild(txt(n,'Koshuna/Title Medium','color/brand/primary','Value'));s.appendChild(txt(l,'Koshuna/Caption','color/text/secondary','Label'));stats.appendChild(s);}profileBody.appendChild(stats);
profileBody.appendChild(rowTile('Режим продавца','Публикуйте блюда для соседей','›'));
profileBody.appendChild(rowTile('Мои блюда','Активные и завершённые','›'));
profileBody.appendChild(rowTile('История заказов','Ваши покупки','›'));
profileBody.appendChild(rowTile('Язык приложения','Русский · Кыргызча','RU'));
profileBody.appendChild(rowTile('Редактировать профиль','Имя, адрес и описание','›'));
profile.appendChild(nav('Profile'));screens.appendChild(screenColumn('05 · Профиль',profile));

figma.viewport.scrollAndZoomIntoView([board]);
await board.screenshot({scale:0.4});
return {
  status:'created',rootNodeId:board.id,createdNodeIds,
  screenIds:[login.id,feed.id,mapScreen.id,create.id,profile.id],
  screenNames:['01 · Вход','02 · Лента','03 · Карта','04 · Новое блюдо','05 · Профиль'],
  bounds:{x:board.x,y:board.y,width:board.width,height:board.height},
  counts:{screens:5,descendants:board.findAll(()=>true).length,totalCreatedNodes:createdNodeIds.length},
};
