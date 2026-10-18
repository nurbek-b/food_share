function rgba(hex) {
  const c = hex.replace('#', '');
  return {
    r: parseInt(c.slice(0, 2), 16) / 255,
    g: parseInt(c.slice(2, 4), 16) / 255,
    b: parseInt(c.slice(4, 6), 16) / 255,
    a: c.length === 8 ? parseInt(c.slice(6, 8), 16) / 255 : 1,
  };
}

function tokenSlug(name) {
  return name.replace(/\s+/g, '-').split('/').join('-').toLowerCase();
}

const createdVariableIds = [];
const mutatedVariableIds = [];
const createdStyleIds = [];
const mutatedCollectionIds = [];

const collections = await figma.variables.getLocalVariableCollectionsAsync();
const allVariables = await figma.variables.getLocalVariablesAsync();

const primitives = collections.find(c => c.name === 'Koshuna Primitives' || c.name === 'FS Primitives');
const semantic = collections.find(c => c.name === 'Koshuna Semantic' || c.name === 'FS Semantic Light');
const dimensions = collections.find(c => c.name === 'Koshuna Dimensions' || c.name === 'FS Spacing & Radius');
if (!primitives || !semantic || !dimensions) throw new Error('Expected existing Koshuna/FS variable collections');

primitives.name = 'Koshuna Primitives';
semantic.name = 'Koshuna Semantic';
dimensions.name = 'Koshuna Dimensions';
mutatedCollectionIds.push(primitives.id, semantic.id, dimensions.id);

const primitiveMode = primitives.modes[0].modeId;
const semanticMode = semantic.modes[0].modeId;
const dimensionMode = dimensions.modes[0].modeId;

const primitiveSpec = [
  { name: 'neutral/white', hex: '#FFFFFF', android: 'Colors.white' },
  { name: 'neutral/black', hex: '#000000', android: 'Colors.black' },
  { name: 'cream/50', hex: '#F9F9F8', android: 'AppColors.backgroundLight' },
  { name: 'cream/100', hex: '#F4F3EF', android: 'AppColors.surfaceLight' },
  { name: 'neutral/300', hex: '#E2E4DE', android: 'AppColors.border' },
  { name: 'neutral/500', hex: '#9CA3AF', android: 'Colors.grey.shade400' },
  { name: 'neutral/600', hex: '#6B7280', android: 'AppColors.textSecondary' },
  { name: 'charcoal/800', hex: '#1F2937', android: 'AppColors.textPrimary' },
  { name: 'dark/900', hex: '#18221B', android: 'AppColors.surfaceDark' },
  { name: 'dark/950', hex: '#101712', android: 'AppColors.backgroundDark' },
  { name: 'forest/primary', hex: '#1E5631', android: 'AppColors.primary' },
  { name: 'emerald/secondary', hex: '#2E7D32', android: 'AppColors.secondary' },
  { name: 'amber/accent', hex: '#F59E0B', android: 'AppColors.accent' },
  { name: 'green/success', hex: '#10B981', android: 'AppColors.success' },
  { name: 'red/error', hex: '#EF4444', android: 'AppColors.error' },
  { name: 'green/pale', hex: '#DCEBDD', android: 'const Color(0xFFDCEBDD)' },
  { name: 'forest/soft', hex: '#E7F1E9', android: 'const Color(0xFFE7F1E9)' },
  { name: 'amber/pale', hex: '#FEF3C7', android: 'const Color(0xFFFEF3C7)' },
  { name: 'blue/community', hex: '#1D4ED8', android: 'const Color(0xFF1D4ED8)' },
  { name: 'food/warm', hex: '#F2D8A7', android: 'const Color(0xFFF2D8A7)' },
];

const existingPrimitives = allVariables.filter(v => v.variableCollectionId === primitives.id);
const reusable = [...existingPrimitives];
const usedPrimitiveIds = new Set();
for (let i = 0; i < primitiveSpec.length; i++) {
  const spec = primitiveSpec[i];
  let v = reusable.find(x => x.name === spec.name && !usedPrimitiveIds.has(x.id));
  if (!v) v = reusable.find(x => !usedPrimitiveIds.has(x.id));
  if (!v) {
    v = figma.variables.createVariable(spec.name, primitives, 'COLOR');
    createdVariableIds.push(v.id);
  } else {
    mutatedVariableIds.push(v.id);
  }
  usedPrimitiveIds.add(v.id);
  v.name = spec.name;
  v.setValueForMode(primitiveMode, rgba(spec.hex));
  v.scopes = [];
  v.setVariableCodeSyntax('WEB', `var(--koshuna-${tokenSlug(spec.name)})`);
  v.setVariableCodeSyntax('ANDROID', spec.android);
  v.setVariableCodeSyntax('iOS', spec.android);
}

const refreshedVariables = await figma.variables.getLocalVariablesAsync();
const primitivesByName = Object.fromEntries(
  refreshedVariables.filter(v => v.variableCollectionId === primitives.id).map(v => [v.name, v]),
);

const semanticSpec = [
  { name: 'color/bg/app', primitive: 'cream/50', scopes: ['FRAME_FILL', 'SHAPE_FILL'], android: 'AppColors.backgroundLight' },
  { name: 'color/bg/surface', primitive: 'cream/100', scopes: ['FRAME_FILL', 'SHAPE_FILL'], android: 'AppColors.surfaceLight' },
  { name: 'color/bg/subtle', primitive: 'forest/soft', scopes: ['FRAME_FILL', 'SHAPE_FILL'], android: 'const Color(0xFFE7F1E9)' },
  { name: 'color/action/primary', primitive: 'amber/accent', scopes: ['FRAME_FILL', 'SHAPE_FILL'], android: 'AppColors.accent' },
  { name: 'color/action/secondary', primitive: 'forest/primary', scopes: ['FRAME_FILL', 'SHAPE_FILL'], android: 'AppColors.primary' },
  { name: 'color/text/primary', primitive: 'charcoal/800', scopes: ['TEXT_FILL'], android: 'AppColors.textPrimary' },
  { name: 'color/text/secondary', primitive: 'neutral/600', scopes: ['TEXT_FILL'], android: 'AppColors.textSecondary' },
  { name: 'color/text/inverse', primitive: 'cream/50', scopes: ['TEXT_FILL'], android: 'AppColors.textOnDark' },
  { name: 'color/brand/primary', primitive: 'forest/primary', scopes: ['FRAME_FILL', 'SHAPE_FILL', 'STROKE_COLOR'], android: 'AppColors.primary' },
  { name: 'color/brand/secondary', primitive: 'emerald/secondary', scopes: ['FRAME_FILL', 'SHAPE_FILL', 'STROKE_COLOR'], android: 'AppColors.secondary' },
  { name: 'color/border/default', primitive: 'neutral/300', scopes: ['STROKE_COLOR'], android: 'AppColors.border' },
  { name: 'color/status/success', primitive: 'green/success', scopes: ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL'], android: 'AppColors.success' },
  { name: 'color/status/warning', primitive: 'amber/accent', scopes: ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL'], android: 'AppColors.warning' },
  { name: 'color/status/error', primitive: 'red/error', scopes: ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL'], android: 'AppColors.error' },
  { name: 'color/icon/primary', primitive: 'forest/primary', scopes: ['SHAPE_FILL', 'STROKE_COLOR'], android: 'AppColors.primary' },
];

const existingSemantic = refreshedVariables.filter(v => v.variableCollectionId === semantic.id);
for (const spec of semanticSpec) {
  let v = existingSemantic.find(x => x.name === spec.name);
  if (!v) {
    v = figma.variables.createVariable(spec.name, semantic, 'COLOR');
    createdVariableIds.push(v.id);
  } else {
    mutatedVariableIds.push(v.id);
  }
  v.setValueForMode(semanticMode, figma.variables.createVariableAlias(primitivesByName[spec.primitive]));
  v.scopes = spec.scopes;
  v.setVariableCodeSyntax('WEB', `var(--koshuna-${tokenSlug(spec.name)})`);
  v.setVariableCodeSyntax('ANDROID', spec.android);
  v.setVariableCodeSyntax('iOS', spec.android);
}

const dimensionSpec = [
  ['spacing/xs', 4, 'GAP'], ['spacing/sm', 8, 'GAP'], ['spacing/md', 12, 'GAP'],
  ['spacing/lg', 16, 'GAP'], ['spacing/xl', 20, 'GAP'], ['spacing/2xl', 24, 'GAP'],
  ['spacing/3xl', 32, 'GAP'], ['radius/sm', 8, 'CORNER_RADIUS'],
  ['radius/md', 14, 'CORNER_RADIUS'], ['radius/lg', 18, 'CORNER_RADIUS'],
  ['radius/xl', 24, 'CORNER_RADIUS'], ['radius/full', 999, 'CORNER_RADIUS'],
];
const existingDimensions = refreshedVariables.filter(v => v.variableCollectionId === dimensions.id);
for (const [name, value, scope] of dimensionSpec) {
  let v = existingDimensions.find(x => x.name === name);
  if (!v) {
    v = figma.variables.createVariable(name, dimensions, 'FLOAT');
    createdVariableIds.push(v.id);
  } else {
    mutatedVariableIds.push(v.id);
  }
  v.setValueForMode(dimensionMode, value);
  v.scopes = [scope];
  v.setVariableCodeSyntax('WEB', `var(--koshuna-${tokenSlug(name)})`);
  v.setVariableCodeSyntax('ANDROID', name.split('/').join('.'));
  v.setVariableCodeSyntax('iOS', name.split('/').join('.'));
}

const textStyleSpec = [
  ['Koshuna/Headline', 'Bold', 22, 28],
  ['Koshuna/Title Large', 'Bold', 20, 26],
  ['Koshuna/Title Medium', 'SemiBold', 16, 22],
  ['Koshuna/Body Large', 'Regular', 15, 22],
  ['Koshuna/Body Medium', 'Regular', 14, 20],
  ['Koshuna/Label', 'SemiBold', 13, 18],
  ['Koshuna/Caption', 'Regular', 12, 16],
];
await Promise.all(['Regular', 'SemiBold', 'Bold'].map(style => figma.loadFontAsync({family:'Roboto', style})));
const existingTextStyles = await figma.getLocalTextStylesAsync();
for (const [name, style, size, lineHeight] of textStyleSpec) {
  let ts = existingTextStyles.find(s => s.name === name);
  if (!ts) {
    ts = figma.createTextStyle();
    createdStyleIds.push(ts.id);
  }
  ts.name = name;
  ts.fontName = {family:'Roboto', style};
  ts.fontSize = size;
  ts.lineHeight = {value:lineHeight, unit:'PIXELS'};
  ts.letterSpacing = {value:0, unit:'PIXELS'};
}

const existingEffects = await figma.getLocalEffectStylesAsync();
let cardShadow = existingEffects.find(s => s.name === 'Koshuna/Card');
if (!cardShadow) {
  cardShadow = figma.createEffectStyle();
  createdStyleIds.push(cardShadow.id);
}
cardShadow.name = 'Koshuna/Card';
cardShadow.effects = [{
  type:'DROP_SHADOW', color:{r:0.12,g:0.16,b:0.22,a:0.10},
  offset:{x:0,y:4}, radius:14, spread:0, visible:true, blendMode:'NORMAL',
}];

return {
  createdVariableIds,
  mutatedVariableIds:[...new Set(mutatedVariableIds)],
  mutatedCollectionIds,
  createdStyleIds,
  counts:{primitives:primitiveSpec.length,semantic:semanticSpec.length,dimensions:dimensionSpec.length,textStyles:textStyleSpec.length,effectStyles:1},
  font:{family:'Roboto',styles:['Regular','SemiBold','Bold']},
};
