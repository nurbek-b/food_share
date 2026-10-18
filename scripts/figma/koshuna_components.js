const createdNodeIds = [];
const page = figma.currentPage;
const existingArea = page.findOne(n => n.type === 'FRAME' && n.name === 'Koshuna Components');
if (existingArea) {
  return {status:'already_exists', rootNodeId:existingArea.id, createdNodeIds:[], childIds:existingArea.children.map(n=>n.id)};
}

const [allVars, textStyles, effectStyles] = await Promise.all([
  figma.variables.getLocalVariablesAsync(),
  figma.getLocalTextStylesAsync(),
  figma.getLocalEffectStylesAsync(),
]);
const V = Object.fromEntries(allVars.map(v => [v.name, v]));
const TS = Object.fromEntries(textStyles.map(s => [s.name, s]));
const cardShadow = effectStyles.find(s => s.name === 'Koshuna/Card');
await Promise.all(['Regular','SemiBold','Bold'].map(style => figma.loadFontAsync({family:'Roboto',style})));

function paint(variableName) {
  return figma.variables.setBoundVariableForPaint(
    {type:'SOLID',color:{r:0,g:0,b:0}}, 'color', V[variableName],
  );
}
function fill(node, variableName) { node.fills = [paint(variableName)]; }
function stroke(node, variableName, weight=1) { node.strokes = [paint(variableName)]; node.strokeWeight = weight; }
function bindRadius(node, variableName) {
  node.setBoundVariable('topLeftRadius', V[variableName]);
  node.setBoundVariable('topRightRadius', V[variableName]);
  node.setBoundVariable('bottomLeftRadius', V[variableName]);
  node.setBoundVariable('bottomRightRadius', V[variableName]);
}
function bindPadding(node, valueName) {
  node.setBoundVariable('paddingTop', V[valueName]);
  node.setBoundVariable('paddingBottom', V[valueName]);
  node.setBoundVariable('paddingLeft', V[valueName]);
  node.setBoundVariable('paddingRight', V[valueName]);
}
function textNode(chars, styleName, colorName='color/text/primary', name='Text') {
  const t = figma.createText();
  createdNodeIds.push(t.id);
  t.name = name;
  t.fontName = {family:'Roboto',style:'Regular'};
  t.characters = chars;
  t.textStyleId = TS[styleName].id;
  t.fills = [paint(colorName)];
  return t;
}
function svgNode(svg, name, size, colorName) {
  const n = figma.createNodeFromSvg(svg);
  createdNodeIds.push(n.id);
  n.name = name;
  n.resize(size, size);
  for (const v of n.findAllWithCriteria({types:['VECTOR']})) {
    if (Array.isArray(v.fills) && v.fills.length) v.fills = [paint(colorName)];
    if (Array.isArray(v.strokes) && v.strokes.length) v.strokes = [paint(colorName)];
  }
  return n;
}
function iconSvg(path, strokeOnly=true) {
  return `<svg width="24" height="24" viewBox="0 0 24 24" fill="${strokeOnly ? 'none' : '#000'}" xmlns="http://www.w3.org/2000/svg"><path d="${path}" ${strokeOnly ? 'stroke="#000" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"' : 'fill="#000"'}/></svg>`;
}

const area = figma.createAutoLayout('VERTICAL');
createdNodeIds.push(area.id);
area.name = 'Koshuna Components';
area.x = 2750;
area.y = 120;
area.resize(560, 100);
area.layoutSizingHorizontal = 'FIXED';
area.primaryAxisSizingMode = 'AUTO';
area.counterAxisSizingMode = 'FIXED';
area.paddingTop = 32; area.paddingBottom = 32; area.paddingLeft = 32; area.paddingRight = 32;
area.itemSpacing = 28;
fill(area, 'color/bg/surface');
bindRadius(area, 'radius/xl');
page.appendChild(area);

const areaTitle = textNode('Компоненты Koshuna', 'Koshuna/Title Large', 'color/text/primary', 'Title');
area.appendChild(areaTitle);

// Abstract neighborhood-help logo.
const logo = figma.createComponent();
createdNodeIds.push(logo.id);
logo.name = 'Logo / Koshuna';
logo.description = 'Abstract mark combining a shared roof and a serving bowl.';
logo.resize(64,64);
logo.fills = [];
const logoSvg = figma.createNodeFromSvg('<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M11 29L32 12L53 29" stroke="#1E5631" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><path d="M17 35C17 46.6 23.7 53 32 53C40.3 53 47 46.6 47 35H17Z" fill="#F59E0B"/><path d="M25 31C25 25.5 28.1 22 32 22C35.9 22 39 25.5 39 31" stroke="#F9F9F8" stroke-width="4" stroke-linecap="round"/></svg>');
createdNodeIds.push(logoSvg.id);
logoSvg.name = 'Editable logo vectors';
logo.appendChild(logoSvg);
area.appendChild(logo);

// Avatar atom.
const avatar = figma.createComponent();
createdNodeIds.push(avatar.id);
avatar.name = 'Avatar';
avatar.description = 'Friendly seller avatar fallback with initials.';
avatar.resize(40,40);
avatar.layoutMode = 'HORIZONTAL';
avatar.primaryAxisAlignItems = 'CENTER'; avatar.counterAxisAlignItems = 'CENTER';
fill(avatar, 'color/bg/subtle');
bindRadius(avatar, 'radius/full');
const avatarText = textNode('А', 'Koshuna/Label', 'color/brand/primary', 'Initials');
avatar.appendChild(avatarText);
const initialsKey = avatar.addComponentProperty('Initials', 'TEXT', 'А');
avatarText.componentPropertyReferences = {characters:initialsKey};
area.appendChild(avatar);

// Primary CTA button.
const button = figma.createComponent();
createdNodeIds.push(button.id);
button.name = 'Button / Primary';
button.description = 'Warm amber primary action used for publishing and confirmation.';
button.resize(326,52);
button.layoutMode = 'HORIZONTAL';
button.primaryAxisSizingMode = 'FIXED'; button.counterAxisSizingMode = 'FIXED';
button.primaryAxisAlignItems = 'CENTER'; button.counterAxisAlignItems = 'CENTER';
fill(button, 'color/action/primary');
bindRadius(button, 'radius/md');
const buttonLabel = textNode('Продолжить', 'Koshuna/Label', 'color/text/primary', 'Label');
button.appendChild(buttonLabel);
const buttonLabelKey = button.addComponentProperty('Label', 'TEXT', 'Продолжить');
buttonLabel.componentPropertyReferences = {characters:buttonLabelKey};
area.appendChild(button);

// Input component.
const input = figma.createComponent();
createdNodeIds.push(input.id);
input.name = 'Input';
input.description = 'Filled Material-style text field for Koshuna forms.';
input.resize(326,64);
input.layoutMode = 'VERTICAL';
input.primaryAxisSizingMode = 'FIXED'; input.counterAxisSizingMode = 'FIXED';
input.paddingTop = 10; input.paddingBottom = 10; input.paddingLeft = 16; input.paddingRight = 16;
input.itemSpacing = 2;
fill(input, 'color/bg/surface'); stroke(input, 'color/border/default'); bindRadius(input, 'radius/md');
const inputLabel = textNode('Номер телефона', 'Koshuna/Caption', 'color/text/secondary', 'Label');
const inputValue = textNode('+996 555 123 456', 'Koshuna/Body Medium', 'color/text/primary', 'Value');
input.appendChild(inputLabel); input.appendChild(inputValue);
const inputLabelKey = input.addComponentProperty('Label', 'TEXT', 'Номер телефона');
const inputValueKey = input.addComponentProperty('Value', 'TEXT', '+996 555 123 456');
inputLabel.componentPropertyReferences = {characters:inputLabelKey};
inputValue.componentPropertyReferences = {characters:inputValueKey};
area.appendChild(input);

// Filter chip variants.
function createChip(name, selected) {
  const c = figma.createComponent();
  createdNodeIds.push(c.id);
  c.name = `Selected=${selected ? 'True' : 'False'}`;
  c.resize(78,36);
  c.layoutMode = 'HORIZONTAL';
  c.primaryAxisSizingMode = 'AUTO'; c.counterAxisSizingMode = 'FIXED';
  c.primaryAxisAlignItems = 'CENTER'; c.counterAxisAlignItems = 'CENTER';
  c.paddingLeft = 14; c.paddingRight = 14;
  fill(c, selected ? 'color/bg/subtle' : 'color/bg/surface');
  if (!selected) stroke(c, 'color/border/default');
  bindRadius(c, 'radius/full');
  const label = textNode(name, 'Koshuna/Caption', selected ? 'color/brand/primary' : 'color/text/secondary', 'Label');
  c.appendChild(label);
  return c;
}
const chipOff = createChip('Все', false);
const chipOn = createChip('Все', true);
const chipSet = figma.combineAsVariants([chipOff,chipOn], area);
createdNodeIds.push(chipSet.id);
chipSet.name = 'Filter Chip';
chipSet.description = 'Category filter with selected and unselected states.';
chipSet.children[0].x = 24; chipSet.children[0].y = 24;
chipSet.children[1].x = 126; chipSet.children[1].y = 24;
chipSet.resizeWithoutConstraints(228,84);
fill(chipSet, 'color/bg/surface'); bindRadius(chipSet, 'radius/md');
const chipLabelKey = chipSet.addComponentProperty('Label', 'TEXT', 'Все');
for (const variant of chipSet.children) {
  const label = variant.findOne(n => n.type === 'TEXT' && n.name === 'Label');
  if (label) label.componentPropertyReferences = {characters:chipLabelKey};
}

// Food card with editable Russian content.
const foodCard = figma.createComponent();
createdNodeIds.push(foodCard.id);
foodCard.name = 'Food Card';
foodCard.description = 'Feed card for a nearby food batch, matching BatchFeedCard in Flutter.';
foodCard.resize(358,342);
foodCard.layoutMode = 'VERTICAL';
foodCard.primaryAxisSizingMode = 'FIXED'; foodCard.counterAxisSizingMode = 'FIXED';
foodCard.paddingTop = 14; foodCard.paddingBottom = 14; foodCard.paddingLeft = 14; foodCard.paddingRight = 14;
foodCard.itemSpacing = 10;
fill(foodCard, 'color/bg/surface'); bindRadius(foodCard, 'radius/lg');
if (cardShadow) foodCard.effectStyleId = cardShadow.id;

const sellerRow = figma.createAutoLayout('HORIZONTAL'); createdNodeIds.push(sellerRow.id);
sellerRow.name = 'Seller'; sellerRow.resize(330,40); sellerRow.layoutSizingHorizontal='FIXED'; sellerRow.counterAxisSizingMode='FIXED'; sellerRow.itemSpacing=10; sellerRow.counterAxisAlignItems='CENTER'; sellerRow.fills=[];
const avatarInstance = avatar.createInstance(); createdNodeIds.push(avatarInstance.id); sellerRow.appendChild(avatarInstance);
const sellerCopy = figma.createAutoLayout('VERTICAL'); createdNodeIds.push(sellerCopy.id); sellerCopy.name='Seller copy'; sellerCopy.itemSpacing=0; sellerCopy.fills=[];
const sellerName = textNode('Айжан, кв. 24', 'Koshuna/Label', 'color/text/primary', 'Seller name');
const sellerDistance = textNode('в вашем доме · 5 мин', 'Koshuna/Caption', 'color/text/secondary', 'Distance');
sellerCopy.appendChild(sellerName); sellerCopy.appendChild(sellerDistance); sellerRow.appendChild(sellerCopy); foodCard.appendChild(sellerRow);

const preview = figma.createFrame(); createdNodeIds.push(preview.id);
preview.name = 'Food preview'; preview.resize(330,196); fill(preview, 'color/bg/subtle'); bindRadius(preview, 'radius/lg'); preview.clipsContent=true;
const bowl = figma.createNodeFromSvg('<svg width="170" height="120" viewBox="0 0 170 120" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M42 46C42 28 54 20 66 12M82 42C82 25 94 18 110 8" stroke="#2E7D32" stroke-width="8" stroke-linecap="round" opacity=".45"/><path d="M25 54H145C145 88 120 108 85 108C50 108 25 88 25 54Z" fill="#F59E0B"/><path d="M35 64H135" stroke="#F9F9F8" stroke-width="7" stroke-linecap="round"/></svg>');
createdNodeIds.push(bowl.id); bowl.name='Editable food illustration'; bowl.x=80; bowl.y=38; preview.appendChild(bowl);
const freshness = figma.createAutoLayout('HORIZONTAL'); createdNodeIds.push(freshness.id); freshness.name='Freshness badge'; freshness.paddingLeft=10; freshness.paddingRight=10; freshness.paddingTop=5; freshness.paddingBottom=5; fill(freshness,'color/status/success'); bindRadius(freshness,'radius/full');
const freshText = textNode('Свежее · 30 мин', 'Koshuna/Caption', 'color/text/inverse', 'Freshness'); freshness.appendChild(freshText); freshness.x=12; freshness.y=12; preview.appendChild(freshness);
foodCard.appendChild(preview);

const footer = figma.createAutoLayout('HORIZONTAL'); createdNodeIds.push(footer.id);
footer.name='Card footer'; footer.resize(330,44); footer.layoutSizingHorizontal='FIXED'; footer.counterAxisSizingMode='FIXED'; footer.primaryAxisAlignItems='SPACE_BETWEEN'; footer.counterAxisAlignItems='CENTER'; footer.fills=[];
const foodCopy = figma.createAutoLayout('VERTICAL'); createdNodeIds.push(foodCopy.id); foodCopy.name='Food copy'; foodCopy.itemSpacing=1; foodCopy.fills=[];
const foodTitle = textNode('Домашний плов', 'Koshuna/Title Medium', 'color/text/primary', 'Food title');
const foodMeta = textNode('Осталось 3 порции', 'Koshuna/Caption', 'color/text/secondary', 'Availability');
foodCopy.appendChild(foodTitle); foodCopy.appendChild(foodMeta);
const price = textNode('180 сом', 'Koshuna/Title Medium', 'color/brand/primary', 'Price');
footer.appendChild(foodCopy); footer.appendChild(price); foodCard.appendChild(footer);
const sellerKey=foodCard.addComponentProperty('Seller','TEXT','Айжан, кв. 24');
const distanceKey=foodCard.addComponentProperty('Distance','TEXT','в вашем доме · 5 мин');
const titleKey=foodCard.addComponentProperty('Title','TEXT','Домашний плов');
const availabilityKey=foodCard.addComponentProperty('Availability','TEXT','Осталось 3 порции');
const priceKey=foodCard.addComponentProperty('Price','TEXT','180 сом');
sellerName.componentPropertyReferences={characters:sellerKey}; sellerDistance.componentPropertyReferences={characters:distanceKey};
foodTitle.componentPropertyReferences={characters:titleKey}; foodMeta.componentPropertyReferences={characters:availabilityKey}; price.componentPropertyReferences={characters:priceKey};
area.appendChild(foodCard);

// Compact map pin atom.
const marker = figma.createComponent(); createdNodeIds.push(marker.id);
marker.name='Map Marker'; marker.description='Map pin for nearby food batches.'; marker.resize(56,64); marker.layoutMode='VERTICAL'; marker.primaryAxisAlignItems='CENTER'; marker.counterAxisAlignItems='CENTER'; marker.paddingTop=8; marker.paddingBottom=8; marker.itemSpacing=2; fill(marker,'color/action/primary'); bindRadius(marker,'radius/full');
const markerIcon=svgNode(iconSvg('M12 21s7-5.2 7-12a7 7 0 1 0-14 0c0 6.8 7 12 7 12Zm0-9a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z',true),'pin',24,'color/text/primary'); marker.appendChild(markerIcon);
const markerPrice=textNode('180', 'Koshuna/Caption','color/text/primary','Price'); marker.appendChild(markerPrice); const markerPriceKey=marker.addComponentProperty('Price','TEXT','180'); markerPrice.componentPropertyReferences={characters:markerPriceKey};
area.appendChild(marker);

// Bottom navigation variants.
const homePath='M3.5 10.5 12 3l8.5 7.5V21h-6v-6h-5v6h-6V10.5Z';
const mapPath='m3 5 6-2 6 2 6-2v16l-6 2-6-2-6 2V5Zm6-2v16m6-14v16';
const profilePath='M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm-7.5 8c.6-4 3.2-6 7.5-6s6.9 2 7.5 6';
function navVariant(active) {
  const nav = figma.createComponent(); createdNodeIds.push(nav.id); nav.name=`Active=${active}`; nav.resize(390,76); nav.layoutMode='HORIZONTAL'; nav.primaryAxisSizingMode='FIXED'; nav.counterAxisSizingMode='FIXED'; nav.primaryAxisAlignItems='SPACE_AROUND'; nav.counterAxisAlignItems='CENTER'; nav.paddingLeft=22; nav.paddingRight=22; fill(nav,'color/bg/surface');
  const items=[['Лента','Feed',homePath],['Карта','Map',mapPath],['Профиль','Profile',profilePath]];
  for(const [label,key,path] of items){
    const item=figma.createAutoLayout('VERTICAL'); createdNodeIds.push(item.id); item.name=`Nav / ${key}`; item.resize(92,54); item.layoutSizingHorizontal='FIXED'; item.counterAxisSizingMode='FIXED'; item.primaryAxisAlignItems='CENTER'; item.counterAxisAlignItems='CENTER'; item.itemSpacing=3; item.fills=[];
    const selected=active===key; if(selected){fill(item,'color/bg/subtle'); bindRadius(item,'radius/full');}
    const icon=svgNode(iconSvg(path,true),`Icon / ${key}`,22,selected?'color/brand/primary':'color/text/secondary'); item.appendChild(icon);
    const labelNode=textNode(label,'Koshuna/Caption',selected?'color/brand/primary':'color/text/secondary','Label'); item.appendChild(labelNode); nav.appendChild(item);
  }
  return nav;
}
const navFeed=navVariant('Feed'), navMap=navVariant('Map'), navProfile=navVariant('Profile');
const navSet=figma.combineAsVariants([navFeed,navMap,navProfile],area); createdNodeIds.push(navSet.id); navSet.name='Bottom Navigation'; navSet.description='Main shell navigation for feed, map, and profile.';
for(let i=0;i<navSet.children.length;i++){navSet.children[i].x=24;navSet.children[i].y=24+i*96;}
navSet.resizeWithoutConstraints(438,24+3*76+2*20+24); fill(navSet,'color/bg/surface'); bindRadius(navSet,'radius/md');

return {
  status:'created',
  rootNodeId:area.id,
  createdNodeIds,
  components:{logo:logo.id,avatar:avatar.id,button:button.id,input:input.id,chipSet:chipSet.id,foodCard:foodCard.id,marker:marker.id,navSet:navSet.id},
  properties:{buttonLabelKey,inputLabelKey,inputValueKey,chipLabelKey,sellerKey,distanceKey,titleKey,availabilityKey,priceKey,markerPriceKey},
  counts:{components:7,componentSets:2,totalCreatedNodes:createdNodeIds.length},
};
