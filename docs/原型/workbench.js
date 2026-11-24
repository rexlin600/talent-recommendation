/* Offline prototype of the non-resume views. The resume host owns navigation and drawers. */
const workbench = (() => {
  'use strict';

  const keys = {
    people: { tab:'all', query:'', city:'', education:'', company:'', role:'', expectedRole:'', expectedCity:'', skill:'', years:'', mode:'MANAGEMENT', page:0, advanced:false },
    jobs: { tab:'all', query:'', owner:'', city:'', portrait:'', source:'', page:0, advanced:false },
    knowledge: { tab:'terms', query:'', kind:'', state:'', advanced:false },
    evaluation: { tab:'all', query:'', type:'', gate:'', review:'', page:0, advanced:false },
    j2p: { job:'J-240318', mode:'precise', tab:'window', group:'ELIGIBLE' }
  };
  const personChanges = new Map();
  const selectedPeople = new Set();
  const weights = [15,20,30,15,5,10,5];
  const matchAxes = ['行业','职能','技能','经历','地点','意向','新近性'];
  const changedAt = () => new Date().toLocaleString('zh-CN',{hour12:false});
  const plain = value => esc(value === null || value === undefined || value === '' ? '—' : value);
  const press = (label, name, args=[], type='', disabled=false) =>
    '<button type="button" class="btn '+type+'" data-wb="'+name+'" data-args="'+esc(JSON.stringify(args))+'"'+(disabled?' disabled':'')+'>'+esc(label)+'</button>';
  const link = (label,name,args=[]) => '<button type="button" class="wb-action" data-wb="'+name+'" data-args="'+esc(JSON.stringify(args))+'">'+esc(label)+'</button>';
  const submit = label => '<button type="submit" class="btn primary">'+esc(label)+'</button>';
  const small = value => '<span class="wb-secondary">'+plain(value)+'</span>';
  const title = (value, sub='') => '<span class="wb-cell-main">'+esc(value)+'</span>'+(sub?small(sub):'');
  const pill = (value, tone='info') => '<span class="wb-status">'+badge(value,tone)+'</span>';
  const note = (message, kind='') => '<div class="wb-message '+kind+'">'+esc(message)+'</div>';
  const empty = (heading, body='') => '<div class="wb-empty"><strong>'+esc(heading)+'</strong>'+esc(body)+'</div>';
  const shell = body => '<div class="wb compact-workbench">'+body+'</div>';
  const sheet = body => '<section class="wb-sheet">'+body+'</section>';
  const section = (heading, body) => '<section class="wb-section">'+(heading?'<h3>'+esc(heading)+'</h3>':'')+body+'</section>';
  const page = (heading, buttons, content) => shell('<header class="compact-page-head wb-page-head"><h1>'+esc(heading)+
    '</h1>'+(buttons?'<div class="actions">'+buttons+'</div>':'')+'</header>'+content);
  const tags = values => values.length ? '<div class="wb-tag-row">'+values.map(x=>tag(x)).join('')+'</div>' : plain(null);
  const facts = values => '<dl class="wb-facts">'+values.map(([k,v])=>'<div><dt>'+esc(k)+'</dt><dd>'+v+'</dd></div>').join('')+'</dl>';
  const heading = (name, actions='') => '<div class="wb-subhead"><h3>'+esc(name)+'</h3><div class="wb-row">'+actions+'</div></div>';
  const tableWidths = {
    people:[240,220,230,350,170,220,112], jobs:[230,120,120,190,110,130,150,160],
    j2p:[230,210,110,140,200,230], knowledgeTerms:[180,220,130,250,120,100],
    knowledgeRelations:[170,170,110,260,190,120], knowledgeSources:[240,180,120,150],
    knowledgeReleases:[230,120,180,120,150,120], evaluation:[190,230,150,120,110,120,150,100]
  };
  const tableColumnBounds = (tableId,column) => {
    const base=Number(tableWidths[tableId]?.[column])||160;
    return {base,min:Math.max(72,Math.min(120,Math.round(base*.55))),max:Math.max(360,Math.round(base*2))};
  };
  const tableStorageKey = 'talent-workbench-table-layout-v3';
  const readTableLayouts = () => { try { return JSON.parse(localStorage.getItem(tableStorageKey)||localStorage.getItem('talent-workbench-table-layout-v2')||'{}')||{}; } catch(error) { return {}; } };
  const tableLayouts = readTableLayouts();
  const tableLayout = (id,count) => {
    const saved=tableLayouts[id],savedOrder=Array.isArray(saved)?saved:(Array.isArray(saved?.order)?saved.order:[]);
    const order=[...new Set([...savedOrder.map(Number).filter(x=>Number.isInteger(x)&&x>=0&&x<count),...Array.from({length:count},(_,i)=>i)])].slice(0,count);
    const defaults=tableWidths[id]||Array.from({length:count},()=>160),widths={};
    for(let index=0;index<count;index++){
      const base=Number(defaults[index])||160,min=Math.max(72,Math.min(120,Math.round(base*.55))),max=Math.max(360,Math.round(base*2));
      const raw=Number(saved?.widths?.[index]);widths[index]=Number.isFinite(raw)?Math.min(max,Math.max(min,raw)):base;
    }
    return {order,widths};
  };
  const tableOrder = (id,count) => {
    return tableLayout(id,count).order;
  };
  const saveTableLayouts = () => { try { localStorage.setItem(tableStorageKey,JSON.stringify(tableLayouts)); } catch(error) {} };
  const saveTableOrder = (id,order) => { const layout=tableLayout(id,tableWidths[id]?.length||order.length);tableLayouts[id]={order,widths:layout.widths};saveTableLayouts(); };
  const tableColumnWidth = (id,index) => tableLayout(id,tableWidths[id]?.length||0).widths[index];
  const saveTableColumnWidth = (id,index,width) => { const layout=tableLayout(id,tableWidths[id]?.length||0);layout.widths[index]=Math.round(width);tableLayouts[id]=layout;saveTableLayouts(); };
  const tableConfig = id => '<div class="wb-table-config"><span>拖动表头调整顺序，拖动表头右侧分隔线调整列宽</span>'+press('恢复默认','resetColumns',[id],'wb-table-reset')+'</div>';
  const table = (headers, rows, message='暂无记录', className='', tableId='', options={}) => {
    if(!rows.length)return empty(message);
    const order=tableId?tableOrder(tableId,headers.length):headers.map((_,i)=>i);
    const widths=tableId?tableLayout(tableId,headers.length).widths:(tableWidths[tableId]||headers.map(()=>160));
    const selection=options.selection,selected=selection?.selected,rowIds=selection?.rowIds||[],allSelected=!!rowIds.length&&rowIds.every(id=>selected?.has(id));
    const selectionWidth=selection?38:0,minWidth=selectionWidth+order.reduce((sum,index)=>sum+widths[index],0);
    const header=order.map(index=>tableId
      ? '<th scope="col" class="wb-column-head" data-wb-table="'+esc(tableId)+'" data-wb-column="'+index+'" draggable="true" tabindex="0" aria-label="'+esc(headers[index])+'，拖动或使用左右方向键调整顺序"><span class="wb-column-title"><i class="wb-column-grip" aria-hidden="true"></i>'+esc(headers[index])+'</span><span class="wb-column-resizer" role="separator" aria-label="调整'+esc(headers[index])+'列宽" aria-orientation="vertical" aria-valuemin="'+tableColumnBounds(tableId,index).min+'" aria-valuemax="'+tableColumnBounds(tableId,index).max+'" aria-valuenow="'+widths[index]+'" aria-valuetext="'+widths[index]+' 像素" tabindex="0" data-wb-table="'+esc(tableId)+'" data-wb-column="'+index+'"></span></th>'
      : '<th scope="col">'+esc(headers[index])+'</th>').join('');
    const selectHead=selection?'<th class="wb-check" scope="col"><input type="checkbox" aria-label="全选当前页人才" data-wb-select="people-page"'+(allSelected?' checked':'')+'></th>':'';
    const body=rows.map((row,rowIndex)=>'<tr>'+(selection?'<td class="wb-check"><input type="checkbox" aria-label="选择'+esc(selection.rowLabels?.[rowIndex]||'当前人才')+'" data-wb-select="people-row" data-wb-id="'+esc(rowIds[rowIndex])+'"'+(selected?.has(rowIds[rowIndex])?' checked':'')+'></td>':'')+order.map(index=>'<td data-wb-cell="'+index+'">'+row[index]+'</td>').join('')+'</tr>').join('');
    const cols=tableId?'<colgroup>'+(selection?'<col style="width:'+selectionWidth+'px">':'')+order.map(index=>'<col data-wb-col="'+index+'" style="width:'+widths[index]+'px">').join('')+'</colgroup>':'';
    return (tableId?tableConfig(tableId):'')+'<div class="wb-table-scroll"><table class="wb-table '+esc(className)+(tableId?' wb-sortable-table':'')+'"'+
      (tableId?' data-wb-table="'+esc(tableId)+'" style="width:'+minWidth+'px;min-width:100%;table-layout:fixed"':'')+'>'+cols+'<thead><tr>'+selectHead+header+
      '</tr></thead><tbody>'+body+'</tbody></table></div>';
  };
  const has = (value, query) => !query || String(value ?? '').toLocaleLowerCase().includes(String(query).trim().toLocaleLowerCase());
  const read = (form,name) => String(new FormData(form).get(name) ?? '').trim();
  const input = (name,label,value='',kind='text',attrs='') =>
    '<label>'+esc(label)+'<input type="'+kind+'" name="'+name+'" value="'+esc(value)+'" '+attrs+'></label>';
  const textarea = (name,label,value='',attrs='') =>
    '<label class="wb-wide">'+esc(label)+'<textarea name="'+name+'" '+attrs+'>'+esc(value)+'</textarea></label>';
  const choices = (name,label,opts,value,attrs='') => '<label>'+esc(label)+'<select name="'+name+'" '+attrs+'>'+opts.map(([k,v])=>
    '<option value="'+esc(k)+'"'+(String(k)===String(value)?' selected':'')+'>'+esc(v)+'</option>').join('')+'</select></label>';
  const form = (name,args,body,cta) => '<form class="wb-form" data-wb-form="'+name+'" data-args="'+esc(JSON.stringify(args))+'">'+body+
    '<div class="wb-form-actions">'+press('取消','close')+submit(cta)+'</div></form>';
  const filters = (name, values) => '<form data-wb-form="filter" data-args="'+esc(JSON.stringify([name]))+'">'+values+'</form>';
  const filterIcon = open => '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="'+(open?'m6 14 6-6 6 6':'m6 10 6 6 6-6')+'"></path></svg>';
  const filterActions = name => '<div class="filter-inline-actions"><button type="submit" class="btn small primary">查询</button>'+press('重置','reset',[name],'small')+
    '<button type="button" class="filter-icon-btn" data-wb="toggleAdvanced" data-args="'+esc(JSON.stringify([name]))+'" aria-label="'+
    (keys[name].advanced?'收起高级筛选':'展开高级筛选')+'" aria-expanded="'+keys[name].advanced+'" title="'+
    (keys[name].advanced?'收起高级筛选':'展开高级筛选')+'">'+filterIcon(keys[name].advanced)+'</button></div>';
  const filterBar = (name,quick,advanced='',chips=[]) => '<div class="filter-bar wb-filter-bar"><div class="filter-row quick">'+quick+
    '<span class="spacer"></span>'+filterActions(name)+'</div>'+(keys[name].advanced&&advanced?'<div class="filter-row advanced wb-filter-advanced">'+advanced+'</div>':'')+
    (chips.length?'<div class="active-filter-strip"><span class="active-filter-label">已选条件</span>'+chips.map(({key,label,value})=>
      '<span class="active-filter-chip">'+esc(label)+'：'+esc(value)+'<button type="button" data-wb="clearFilter" data-args="'+esc(JSON.stringify([name,key]))+'" aria-label="移除'+esc(label)+'筛选" title="移除">×</button></span>').join('')+'</div>':'')+'</div>';
  const compactFilterForm = (name,quick,advanced='',chips=[]) => filterBar(name,quick,advanced,chips)
    .replace('<div class="filter-bar wb-filter-bar">','<form class="filter-bar wb-filter-bar" data-wb-form="filter" data-args="'+esc(JSON.stringify([name]))+'">')
    .replace(/<\/div>$/,'</form>');
  const dataMark = (value,tone='blue') => '<span class="wb-data-mark '+tone+'"><i aria-hidden="true"></i>'+plain(value)+'</span>';
  const tabRow = (name,key,opts,current) => '<div class="wb-tabs" aria-label="列表视图">'+opts.map(([id,label,count])=>
    '<button type="button" data-wb="filterValue" data-args="'+esc(JSON.stringify([name,key,id]))+'" aria-pressed="'+(id===current)+'">'+esc(label)+
    (count===undefined?'':'<span class="wb-tab-count">'+count+'</span>')+'</button>').join('')+'</div>';
  const drawer = (titleText, subtitle, tabs, current, action, args, body, footer='') => {
    const buttons = tabs.map(([key,label])=>'<button type="button" data-wb="'+action+'" data-args="'+
      esc(JSON.stringify([...args,key]))+'" class="'+(key===current?'active':'')+'" aria-pressed="'+(key===current)+'">'+esc(label)+'</button>').join('');
    modal(titleText,subtitle,'<div class="drawer-shell wb">'+(tabs.length?'<div class="drawer-tabs">'+buttons+'</div>':'')+
      '<div class="drawer-content wb-drawer">'+body+'</div>'+(footer?'<div class="modal-actions">'+footer+'</div>':'')+'</div>');
  };
  const redraw = () => render();
  const replaceDrawer = renderDrawer => replaceCurrentDrawer(renderDrawer);

  const layouts = [
    ['客观事实',['基础与位置','教育与资质','职业时间线','项目与交付']],
    ['求职意向',['求职方向','条件与薪酬','可用性','转型边界']],
    ['经验与能力',['行业实践','职能实践','技能实践','复杂度与角色','能力分']],
    ['解释与覆盖',['优势与迁移','资料风险','覆盖与新鲜度']]
  ];
  const personStatus = {ACTIVE:['活跃','ok'],FROZEN:['冻结','warn']};
  const profileStatus = {READY:['已就绪','ok'],PENDING:['待构建','warn'],STALE:['重建中','warn'],UNAVAILABLE:['不可用','bad']};
  const profileTag = state => pill(...profileStatus[state]);
  const sourceReceivedAt = source => Date.parse(resumeReceivedDateTime(source))||0;
  const linked = id => resumes.filter(r=>r.personId===id && r.identity==='已确认' &&
    (lifecycleMeta(r).label==='已入库'||(lifecycleMeta(r).label==='解析中'&&r.versions>0)))
    .sort((a,b)=>sourceReceivedAt(b)-sourceReceivedAt(a));
  function peopleRecords(){
    const ids = new Set([...people.map(p=>p.id),...resumes.filter(r=>r.identity==='已确认'&&r.personId).map(r=>r.personId)]);
    return Array.from(ids,id=>{
      const sources=linked(id);
      const raw=people.find(x=>x.id===id);
      const record=personChanges.get(id)||{};
      const primary=sources.find(source=>source.id===record.sourceId)||sources[0];
      const registered=raw||primary;
      if(!registered)return null;
      const data=sources.map(r=>({r, facts:resumeStructuredFacts(r)}));
      const work = [];
      const projects = [];
      const educationHistory = [];
      const seen = new Set();
      const seenEducation = new Set();
      for(const {r,facts:detail} of data){
        for(const item of detail.education || []){
          const fingerprint=JSON.stringify(item);
          if(seenEducation.has(fingerprint))continue;
          seenEducation.add(fingerprint);
          educationHistory.push({item,source:r});
        }
        for(const item of detail.work || []){
          const fingerprint=JSON.stringify(item.slice(0,3));
          if(seen.has(fingerprint))continue;
          seen.add(fingerprint);
          work.push({item,source:r});
        }
        for(const item of detail.projects || []){
          const fingerprint=JSON.stringify(item.slice(0,3));
          if(seen.has(fingerprint))continue;
          seen.add(fingerprint);
          projects.push({item,source:r});
        }
      }
      const base=data.find(entry=>entry.r.id===primary?.id)?.facts;
      const current=work[0]?.item;
      const skills=[...new Set([...sources.flatMap(r=>r.skills||[]),...(raw?.skills||[])])];
      const fallbackIntent=typeof raw?.intent==='string'?(()=>{const parts=raw.intent.split(' · ');return{title:raw.role,city:parts[0]||'',salary:parts[1]||'',arrival:parts[2]||''};})():null;
      const education=primary?resumeEducation(primary):(raw?.edu?{degree:raw.edu,school:'院校待确认'}:null);
      if(!educationHistory.length&&education)educationHistory.push({item:['时间待确认',education.school,education.degree],source:null});
      const industries=[...new Set(work.flatMap(({item})=>String(item[3]||'').split(' · ').slice(1).join(' · ').split(/[\/、]/).map(x=>x.trim()).filter(Boolean)))];
      return {
        id, name:registered.name, state:record.state || (id==='T-100366'?'FROZEN':'ACTIVE'),
        profile:record.profile || (sources.length?'READY':'PENDING'), version:record.version ?? (sources.length?1:0),
        city:record.city ?? primary?.city ?? raw?.city ?? '', years:primary?.exp ?? raw?.exp ?? null, education,
        gender:primary?resumeGender(primary):'未声明', age:primary?.age ?? null,
        intent:record.intent || (base?{title:primary.role,city:base.intention.cities,salary:base.intention.salary,arrival:base.intention.arrival,nature:base.intention.nature}:fallbackIntent),
        primary, data, sources, work, projects, educationHistory, industries, skills,
        company:current?.[1]||raw?.company, role:current?.[2]||raw?.role, currentPeriod:current?.[0]||'时间待确认',
        reason:record.reason, sourceId:record.sourceId
      };
    }).filter(Boolean);
  }
  const person = id => peopleRecords().find(item=>item.id===id);
  const sourceLink = r => !!r && link(r.file,'resume',[r.id]);
  const profileGenderMark = gender => {
    const value=plain(gender||'未声明'),tone=gender==='女'?'female':gender==='男'?'male':'unknown';
    const icon=gender==='女'?'<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="5"></circle><path d="M12 13v8M8.5 18h7"></path></svg>':
      gender==='男'?'<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="9" cy="15" r="5"></circle><path d="m12.5 11.5 6-6M14 5h5v5"></path></svg>':
      '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8"></circle><path d="M10 9a2 2 0 1 1 3 1.7c-.7.4-1 1-1 1.8M12 16h.01"></path></svg>';
    return '<span class="gender-mark '+tone+'" aria-label="性别：'+value+'">'+icon+value+'</span>';
  };
  const profileCityMark = city => '<span class="city-mark '+(city?'current':'unknown')+'">'+plain(city)+'</span>';
  const profileEducationMark = degree => {
    const value=plain(degree),tone=/博士|博士后/.test(degree)?'doctor':/硕士/.test(degree)?'master':/本科/.test(degree)?'bachelor':/大专|专科/.test(degree)?'college':/高中|中专|技校/.test(degree)?'high-school':/初中|小学|初中及以下/.test(degree)?'junior':'unknown';
    return '<span class="education-mark '+tone+'">'+value+'</span>';
  };
  const nameCell = p => '<div class="wb-person wb-talent-person"><button type="button" class="person-avatar candidate-avatar-button wb-talent-avatar-button" data-wb="personAvatar" data-args="'+
    esc(JSON.stringify([p.id]))+'" aria-label="放大查看'+esc(p.name)+'的头像" title="点击放大头像">'+esc(p.name.charAt(0))+
    '</button><div>'+link(p.name,'person',[p.id])+'<div class="wb-talent-profile">'+profileGenderMark(p.gender)+'<span>'+
    (p.age===null?'年龄待确认':plain(p.age+'岁'))+'</span>'+profileCityMark(p.city)+'</div><div class="wb-talent-profile">'+profileEducationMark(p.education?.degree)+
    '<span class="wb-talent-school" title="'+plain(p.education?.school)+'">'+plain(p.education?.school)+'</span></div></div></div>';
  const latestRoleCell = p => '<div class="wb-talent-latest"><span class="wb-talent-latest-role">'+plain(p.role||'—')+'</span><div class="wb-talent-latest-meta">'+
    dataMark(p.company,'indigo')+'<span class="wb-talent-latest-period">'+plain(p.currentPeriod)+'</span></div></div>';
  const intentCell = p => p.intent?'<div class="wb-talent-intent">'+title(p.intent.title||'—')+
    '<div class="wb-talent-meta">'+dataMark(p.intent.city,'cyan')+dataMark(p.intent.salary,'orange')+dataMark(p.intent.arrival,'green')+'</div></div>':plain(null);
  const educationCell = p => '<div class="wb-talent-history">'+p.educationHistory.slice(0,2).map(({item})=>
    '<div class="wb-talent-history-row"><span>'+plain(item[0])+'</span><b title="'+plain(item[1])+'">'+plain(item[1])+'</b><em title="'+plain(item[2])+'">'+plain(item[2])+'</em></div>').join('')+
    (p.educationHistory.length>2?small('另有 '+(p.educationHistory.length-2)+' 段'):'')+'</div>';
  const workCell = p => p.work.length?'<div class="wb-talent-history">'+p.work.slice(0,2).map(({item})=>
    '<div class="wb-talent-history-row"><span>'+plain(item[0])+'</span><b title="'+plain(item[1])+'">'+plain(item[1])+'</b><em title="'+plain(item[2])+'">'+plain(item[2])+'</em></div>').join('')+
    (p.work.length>2?small('另有 '+(p.work.length-2)+' 段'):'')+'</div>':plain(null);
  const industryCell = p => p.industries.length?tags(p.industries.slice(0,4)):plain(null);
  const skillCell = p => p.skills.length?'<div class="wb-tag-row">'+p.skills.slice(0,5).map(x=>tag(x,'skill')).join('')+
    (p.skills.length>5?'<span class="wb-tag-more">+'+(p.skills.length-5)+'</span>':'')+'</div>':plain(null);
  const personActionsCell = p => '<div class="wb-talent-row-actions">'+link('详情','person',[p.id])+link('编辑','editPerson',[p.id])+'</div>';
  const peopleTabs = [['all','全部人才'],['ACTIVE','活跃'],['PENDING','待构建画像'],['STALE','重建中'],['FROZEN','冻结']];
  const peopleStatusTabs = (rows,current) => '<div class="compact-resume-status-tabs talent-status-tabs"><div class="card"><div class="tabs" role="tablist" aria-label="按人才状态查看">'+
    peopleTabs.map(([id,label])=>'<button type="button" role="tab" class="'+(id===current?'active':'')+'" aria-selected="'+(id===current)+'" data-wb="filterValue" data-args="'+
      esc(JSON.stringify(['people','tab',id]))+'">'+esc(label)+'<span class="count">'+rows.filter(item=>id==='all'||item.state===id||item.profile===id).length+'</span></button>').join('')+
    '</div></div></div>';
  function peoplePage(){
    const current=keys.people;
    let rows=peopleRecords().filter(p=> (current.mode!=='SEMANTIC'||(p.state==='ACTIVE'&&p.profile==='READY')) &&
      (has(p.name,current.query)||has(p.id,current.query)||has(p.role,current.query)||has(p.company,current.query)||p.skills.some(s=>has(s,current.query))) &&
      has(p.city,current.city)&&has(p.education?.degree,current.education)&&
      (!current.company&&!current.role||p.work.some(({item})=>has(item[1],current.company)&&has(item[2],current.role))||
        has(p.company,current.company)&&has(p.role,current.role))&&
      has(p.intent?.title,current.expectedRole)&&has(p.intent?.city,current.expectedCity)&&
      (!current.skill||p.skills.some(s=>has(s,current.skill)))&& (!current.years||(p.years!==null && Number(p.years)>=Number(current.years))));
    const selectTab=(item,tab)=>tab==='all'||item.state===tab||item.profile===tab;
    const tabs=peopleStatusTabs(rows,current.tab);
    rows=rows.filter(p=>selectTab(p,current.tab));
    const pageRows=paginateList('people',rows).rows;
    const body=pageRows.map(p=>[
      nameCell(p),latestRoleCell(p),intentCell(p),workCell(p),industryCell(p),skillCell(p),personActionsCell(p)
    ]);
    const advanced='<div class="wb-filter-grid">'+
      input('company','任职公司',current.company)+input('role','实际任职职位',current.role)+input('expectedRole','期望职位',current.expectedRole)+
      input('expectedCity','期望城市',current.expectedCity)+input('skill','技能',current.skill)+input('years','最低工作年限',current.years,'number','min="0"')+
      '</div>';
    const quick=
      '<input class="input wb-search" name="query" aria-label="搜索人才" placeholder="姓名 / 人才 ID / 公司 / 技能" value="'+esc(current.query)+'">'+
      '<input class="input" name="city" aria-label="当前城市" placeholder="当前城市" value="'+esc(current.city)+'">'+
      '<select class="select" name="education" aria-label="最高学历">'+
      [['','全部学历'],['大专','大专'],['本科','本科'],['硕士','硕士'],['博士','博士']].map(([key,label])=>option(key,label,current.education)).join('')+'</select>'+
      '<select class="select" name="mode" aria-label="查询方式">'+[['MANAGEMENT','人才管理'],['SEMANTIC','语义发现']].map(([key,label])=>option(key,label,current.mode)).join('')+
      '</select>';
    const chips=[["query","关键词",current.query],["city","当前城市",current.city],["education","学历",current.education],
      ["company","任职公司",current.company],["role","实际职位",current.role],["expectedRole","期望职位",current.expectedRole],
      ["expectedCity","期望城市",current.expectedCity],["skill","技能",current.skill],["years","最低年限",current.years]].filter(x=>x[2]).map(([key,label,value])=>({key,label,value}));
    const controls=compactFilterForm('people',quick,advanced,chips);
    const modeNote=current.mode==='SEMANTIC'?note('语义发现仅查询画像已就绪的活跃人才。原型以本地样例展示返回。'):'';
    const bulk=selectedPeople.size?'<div class="bulk-bar talent-bulk-bar"><span>已选择 <b>'+selectedPeople.size+'</b> 位人才</span><div class="actions">'+
      press('导出清单','exportPeople',[],'small')+press('取消选择','clearPeopleSelection',[],'small')+'</div></div>':'';
    const list=bulk+'<div class="card talent-list-card">'+modeNote+
      table(['基本信息','最近任职','求职意向','工作经历','行业经验','技能','操作'],body,'没有符合筛选条件的人才','talent-list-table','people',{
        selection:{rowIds:pageRows.map(p=>p.id),rowLabels:pageRows.map(p=>p.name),selected:selectedPeople}
      })+
      paginationComponent('people',rows.length)+'</div>';
    return '<section class="compact-resume-workspace wb compact-workbench talent-compact-workspace" aria-label="人才管理工作台">'+
      '<header class="compact-page-head"><h1>人才管理</h1><div class="actions">'+press('处理简历归属','resumeReview')+'</div></header>'+
      '<section class="compact-resume-page talent-compact-page">'+tabs+controls+list+'</section></section>';
  }
  const personDetailSections = [
    ['basic','基本信息'],['intention','求职意向'],['education','教育经历'],['work','工作经历'],
    ['projects','项目经历'],['credentials','证书与技能'],['self','自我评价']
  ];
  const personDetailFact = (label,value) => '<div class="structured-fact"><dt>'+esc(label)+'</dt><dd>'+value+'</dd></div>';
  const personEmptyDetail = label => '<p class="muted">暂无可确认的'+esc(label)+'</p>';
  const uniqueValues = values => [...new Map(values.filter(Boolean).map(value=>[
    typeof value==='string'?value:JSON.stringify(value),value
  ])).values()];
  const personSourceReference = source => source
    ? '<span class="person-section-source"><span class="person-section-source-label">来源：</span>'+link(source.id,'resume',[source.id])+'</span>'
    : '<span class="person-section-source unavailable"><span class="person-section-source-label">来源：</span><em>暂无关联简历</em></span>';
  const personAggregateReference = sources => sources.length
    ? '<span class="person-section-source aggregate"><span class="person-section-source-label">来源：</span>'+sources.map((source,index)=>(index?'<span class="person-section-source-separator">、</span>':'')+link(source.id,'resume',[source.id])).join('')+'</span>'
    : '<span class="person-section-source unavailable"><span class="person-section-source-label">来源：</span><em>暂无关联简历</em></span>';
  const personResumeSection = (key,label,body,idPrefix,sourceMarkup='') => '<section class="structured-section" id="'+idPrefix+'-'+key+'" aria-labelledby="'+
    idPrefix+'-'+key+'-heading" tabindex="-1"><div class="person-section-heading"><h3 id="'+idPrefix+'-'+key+'-heading">'+esc(label)+'</h3>'+sourceMarkup+'</div>'+body+'</section>';
  function personProfileSummary(p,idPrefix,source,base,showSource=true){
    const gender=source?resumeGender(source):p.gender,ageValue=source?.age ?? p.age,age=ageValue===null||ageValue==='—'?'年龄待确认':ageValue+'岁';
    const city=source?.city ?? p.city,education=source?resumeEducation(source):p.education,years=source?.exp ?? p.years;
    const contact=(label,value)=>'<div><span>'+esc(label)+'</span><b>'+plain(value)+'</b></div>';
    const currentWork=base?.work?.[0],current=currentWork?[currentWork[1],currentWork[2],currentWork[0]].filter(Boolean).join(' · '):
      [source?.company||p.company,source?.role||p.role,p.currentPeriod].filter(Boolean).join(' · ');
    return '<section class="resume-profile-card person-profile-card" id="'+idPrefix+'-basic" tabindex="-1" role="region" aria-labelledby="'+idPrefix+'-name">'+
      (showSource?'<div class="person-profile-source-row">'+personSourceReference(source)+'</div>':'')+
      '<div class="resume-profile-main"><span class="person-avatar" aria-hidden="true">'+esc(p.name.charAt(0))+'</span><div><div class="resume-profile-heading"><h2 id="'+
      idPrefix+'-name">'+esc(source?.name||p.name)+'</h2><span class="resume-profile-experience">'+(years===null?'工作年限待确认':plain(years+'年工作经验'))+'</span></div><div class="resume-profile-facts">'+
      profileGenderMark(gender)+'<span class="profile-age">'+plain(age)+'</span>'+profileCityMark(city)+profileEducationMark(education?.degree)+
      '<span class="profile-school">'+plain(education?.school)+'</span></div><div class="resume-profile-contact">'+
      contact('手机号',base?.contacts?.phone?.masked ?? source?.phone)+contact('邮箱',base?.contacts?.email?.masked)+contact('微信号',base?.contacts?.wechat?.masked)+'</div></div></div>'+
      '<div class="resume-profile-groups"><div class="resume-profile-group"><strong>当前任职</strong><div class="resume-profile-tags"><span class="person-current-role">'+plain(current)+'</span></div></div>'+
      '<div class="resume-profile-group"><strong>档案状态</strong><div class="resume-profile-tags">'+pill(...personStatus[p.state])+profileTag(p.profile)+
      '<span class="credential-token">画像 v'+esc(p.version||0)+'</span></div></div></div></section>';
  }
  function personOverview(p){
    const idPrefix='person-section-'+String(p.id).replace(/[^a-zA-Z0-9_-]/g,'-');
    const source=p.sources.find(item=>item.id===p.sourceId)||p.sources[0],sourceFacts=p.data.find(item=>item.r.id===source?.id)?.facts;
    const job=source?resumeJobStatusMeta(source):{label:'未知',tone:'unknown'},arrival=p.intent?.arrival;
    const intention=p.intent?'<dl class="structured-facts">'+[
      ['期望职位','<span class="intent-emphasis intent-role">'+plain(p.intent.title)+'</span>'],
      ['期望城市','<span class="intent-emphasis intent-city">'+plain(p.intent.city)+'</span>'],
      ['期望薪资','<span class="intent-emphasis intent-salary">'+plain(p.intent.salary)+'</span>'],
      ['求职状态','<span class="intent-emphasis intent-status '+esc(job.tone)+'">'+plain(job.label)+'</span>'],
      ['到岗时间','<span class="arrival-time '+esc(resumeArrivalTone(arrival))+'">'+plain(arrival)+'</span>'],['工作性质',plain(p.intent.nature||'全职')]
    ].map(([label,value])=>personDetailFact(label,value)).join('')+'</dl>':personEmptyDetail('求职意向');
    const educationRows=sourceFacts?.education||(!source?p.educationHistory.map(row=>row.item):[]);
    const education=educationRows.length?'<table class="structured-education-table"><thead><tr><th>时间</th><th>学校</th><th>学历</th><th>专业</th></tr></thead><tbody>'+educationRows.map(item=>{
      const detail=String(item[2]||'').split(' · ');
      return '<tr><td>'+plain(item[0])+'</td><td>'+plain(item[1])+'</td><td>'+plain(detail[0])+'</td><td>'+plain(detail.slice(1).join(' · ')||'专业待确认')+'</td></tr>';
    }).join('')+'</tbody></table>':personEmptyDetail('教育经历');
    const work=p.work.length?'<div class="resume-experience-list">'+p.work.map(({item,source:itemSource})=>'<article class="resume-experience"><div class="resume-experience-period">'+plain(item[0])+
      '</div><div><div class="person-experience-heading"><div class="resume-experience-title">'+plain(item[1])+' · '+plain(item[2])+'</div>'+personSourceReference(itemSource)+'</div><div class="resume-experience-meta">'+plain(item[3])+
      '</div>'+(Array.isArray(item[4])&&item[4].length?'<ul class="resume-experience-points">'+item[4].map(point=>'<li>'+plain(point)+'</li>').join('')+'</ul>':'')+'</div></article>').join('')+
      '</div>':personEmptyDetail('工作经历');
    const projects=p.projects.length?'<div class="resume-experience-list">'+p.projects.map(({item,source:itemSource})=>'<article class="resume-experience"><div class="resume-experience-period">'+plain(item[2])+
      '</div><div><div class="person-experience-heading"><div class="resume-experience-title">'+plain(item[0])+' · '+plain(item[1])+'</div>'+personSourceReference(itemSource)+'</div><div class="resume-experience-meta">'+plain(item[3])+
      '</div><ul class="resume-experience-points"><li>'+plain(item[4])+'</li>'+(Array.isArray(item[5])?item[5].map(point=>'<li>'+plain(point)+'</li>').join(''):'')+'</ul></div></article>').join('')+
      '</div>':personEmptyDetail('项目经历');
    const credentials=uniqueValues(p.data.flatMap(({facts:detail})=>detail.credentials?.certificates||[]));
    const tools=uniqueValues(p.data.flatMap(({facts:detail})=>detail.credentials?.tools||[]));
    const languages=uniqueValues(p.data.flatMap(({facts:detail})=>detail.credentials?.languages||[]));
    const specialties=uniqueValues(p.data.flatMap(({facts:detail})=>detail.specialties||[]).concat(p.sources.flatMap(item=>item.specialties||item.strengths||[])));
    const mentionCorpus=p.data.map(({facts:detail})=>JSON.stringify([detail.work,detail.projects,detail.credentials,detail.specialties,detail.self])).join(' ').toLocaleLowerCase();
    const globalSkillVocabulary=[...new Set(resumes.flatMap(item=>item.skills||[]))];
    const mentionedSkills=globalSkillVocabulary.filter(skill=>mentionCorpus.includes(String(skill).toLocaleLowerCase()));
    const skillProfiles=[...new Map(p.sources.flatMap(item=>normalizedResumeSkills(item)).map(skill=>[skill.canonical,skill])).values()];
    const knownSkills=new Set(skillProfiles.map(skill=>skill.canonical));
    uniqueValues([...p.skills,...tools,...specialties,...mentionedSkills]).forEach(skill=>{if(!knownSkills.has(skill)){skillProfiles.push({canonical:skill,level:'待判断'});knownSkills.add(skill);}});
    const skillMarkup=skillProfiles.map(skillProficiencyTag).join('')||'<span class="muted">未填写</span>';
    const certificateMarkup=credentials.map(item=>typeof item==='string'?'<span class="credential-token">'+plain(item)+'</span>':
      '<span class="certificate-item"><span class="certificate-name">'+plain(item.name)+'</span><span class="certificate-status '+(item.status==='有效'?'valid':'expired')+'">'+plain(item.status)+'</span><span class="certificate-expiry">'+plain(item.validUntil)+'</span></span>').join('');
    const tokenList=values=>values.map(value=>'<span class="credential-token">'+plain(value)+'</span>').join('')||'<span class="muted">未填写</span>';
    const credentialSection='<p class="resume-fact-note">汇总所有关联简历的工作经历、项目经历、证书、技能、特长与自我评价中明确出现的证书和技能。</p><div class="credential-grid"><div class="credential-label">专业技能</div><div class="credential-values">'+
      skillMarkup+'</div><div class="credential-label">证书 / 成果</div><div class="credential-values">'+(certificateMarkup||'<span class="muted">未填写</span>')+
      '</div><div class="credential-label">工具</div><div class="credential-values">'+tokenList(tools)+'</div><div class="credential-label">语言</div><div class="credential-values">'+tokenList(languages)+'</div></div>';
    const self=sourceFacts?.self;
    const blockSource=personSourceReference(source);
    const aggregateSource=personAggregateReference(p.sources);
    const sections=personResumeSection('intention','求职意向',intention,idPrefix,blockSource)+personResumeSection('education','教育经历',education,idPrefix,blockSource)+
      personResumeSection('work','工作经历',work,idPrefix)+personResumeSection('projects','项目经历',projects,idPrefix)+
      personResumeSection('credentials','证书与技能',credentialSection,idPrefix,aggregateSource)+personResumeSection('self','自我评价',self?'<p class="resume-self-evaluation">'+plain(self)+'</p>':personEmptyDetail('自我评价'),idPrefix,blockSource);
    const links=personDetailSections.map(([key,label],index)=>'<a href="#'+idPrefix+'-'+key+'"'+(index===0?' aria-current="location"':'')+'>'+esc(label)+'</a>').join('');
    return '<div class="resume-overview-layout person-overview-layout"><nav class="resume-directory" aria-label="人才档案目录"><b class="resume-directory-title">目录</b>'+links+
      '</nav><div class="resume-overview-main">'+personProfileSummary(p,idPrefix,source,sourceFacts)+'<div class="resume-section-stack">'+sections+'</div></div></div>';
  }
  function profileDimensions(p){
    const detail=[
      p.city,p.education?.degree,p.work.length?p.work.length+' 段去重经历':'',p.projects.length?p.projects.length+' 个项目':'',
      p.intent?.title,p.intent?.salary,p.intent?.arrival,'',
      '',p.role,p.skills.join('、'),'', '', '',p.reason||'',p.sources.length?p.sources.length+' 份当前合法来源':''
    ];
    let n=0;
    return layouts.map(([layer,items])=>sheet(section(layer,table(['维度','当前结果','依据'],
      items.map(item=>{const v=detail[n++];return [plain(item),v?plain(v):pill('未知','neutral'),v&&p.primary?sourceLink(p.primary):plain(null)];}))))).join('');
  }
  function capabilityPanel(p){
    if(p.profile!=='READY'||!p.sources.length)return sheet(section('职能族能力卡',note('暂无已发布的能力卡。')));
    const example=p.id==='T-100238'?p.projects.find(row=>row.item[1]&&row.item[3]&&row.item[4]):null;
    const items=[
      ['职能实践', example?'2 级 · 独立交付':'待核',example?example.item[3]:'暂无可归属的独立交付'],
      ['行业实践','待核','需要可定位的行业业务交付'],
      ['技能实践','待核',p.skills.length?'有技能线索，实践深度待确认':'暂无可用实践材料'],
      ['复杂度','待核','需要可核对的约束或问题边界'],
      ['个人贡献',example?'2 级 · 个人交付可定位':'待核',example?example.item[4]:'缺少可归属的成果'],
      ['使用时效','未知','缺少评分所需的最近实践确认']
    ];
    return sheet(section('职能族能力卡',facts([['职能族',plain(p.role)],['总分',plain(null)],['材料覆盖',plain('不足')]])+
      table(['能力维度','等级','依据','来源'],items.map(([name,level,detail])=>[plain(name),plain(level),plain(detail),
        level.startsWith('2')&&example?sourceLink(example.source):plain(null)]))));
  }
  const personResumeName = resume => [resume.name,resume.role].filter(Boolean).join(' · ');
  const personResumeUpdateMeta = resume => {
    const version=typeof resumeVersionRows==='function'?resumeVersionRows(resume)[0]:null;
    return {
      operator:resume.updatedBy||version?.operator||(resume.versions>1?'林晓':'系统'),
      label:resume.updatedAt||resume.received||'时间待确认',
      value:Date.parse(resume.updatedAt||resumeReceivedDateTime(resume))||0
    };
  };
  const personResumeSource = resume => '<span class="person-resume-source"><b>'+plain(resume.source)+'</b><span>'+plain(resume.sourceType)+'</span></span>';
  const personResumeFact = (label,value) => '<div class="person-resume-fact"><dt>'+esc(label)+'</dt><dd>'+value+'</dd></div>';
  function personResumesPanel(p){
    const history=[...p.sources].sort((a,b)=>personResumeUpdateMeta(b).value-personResumeUpdateMeta(a).value),latest=history[0];
    const idPrefix='person-resumes-'+String(p.id).replace(/[^a-zA-Z0-9_-]/g,'-');
    const latestFacts=p.data.find(item=>item.r.id===latest?.id)?.facts;
    const basic=personProfileSummary(p,idPrefix,latest,latestFacts,false);
    if(!latest)return '<div class="person-resumes-layout">'+basic+'<section class="person-resume-card"><div class="person-resume-card-head"><h3>最新简历</h3></div>'+personEmptyDetail('关联简历')+'</section></div>';
    const latestMeta=personResumeUpdateMeta(latest);
    const latestCard='<section class="person-resume-card person-latest-resume" aria-labelledby="'+idPrefix+'-latest-heading"><div class="person-resume-card-head"><div><h3 id="'+idPrefix+
      '-latest-heading">最新简历</h3><p>按更新时间确定的当前最新简历</p></div>'+pill('最新','info')+'</div><dl class="person-resume-facts">'+
      personResumeFact('简历编号','<span class="mono">'+plain(latest.id)+'</span>')+personResumeFact('简历名称',plain(personResumeName(latest)))+
      personResumeFact('简历原件',sourceLink(latest))+personResumeFact('来源',personResumeSource(latest))+personResumeFact('更新人',plain(latestMeta.operator))+
      personResumeFact('更新时间','<time datetime="'+esc(resumeReceivedDateTime(latest))+'">'+plain(latestMeta.label)+'</time>')+'</dl></section>';
    const historyRows=history.map(resume=>{const meta=personResumeUpdateMeta(resume);return '<tr><td><span class="mono">'+plain(resume.id)+'</span></td><td>'+plain(personResumeName(resume))+
      '</td><td>'+sourceLink(resume)+'</td><td>'+personResumeSource(resume)+'</td><td>'+plain(meta.operator)+'</td><td><time datetime="'+esc(resumeReceivedDateTime(resume))+'">'+plain(meta.label)+'</time></td></tr>';}).join('');
    const historyCard='<section class="person-resume-card" aria-labelledby="'+idPrefix+'-history-heading"><div class="person-resume-card-head"><div><h3 id="'+idPrefix+
      '-history-heading">历史简历</h3><p>全部关联简历，按更新时间倒序排列</p></div><span class="wb-count-caption">共 '+history.length+' 份</span></div><div class="person-resume-table-wrap"><table class="person-resume-history-table"><thead><tr><th>简历编号</th><th>简历名称</th><th>简历原件</th><th>来源（渠道、方式）</th><th>更新人</th><th>更新时间</th></tr></thead><tbody>'+historyRows+'</tbody></table></div></section>';
    return '<div class="person-resumes-layout">'+basic+latestCard+historyCard+'</div>';
  }
  function personView(id,tab='overview'){
    const p=person(id);
    if(!p){toast('人才记录暂不可查看');return;}
    const stats=sheet('<div class="wb-hero"><div class="wb-person"><span class="person-avatar" aria-hidden="true">'+esc(p.name.charAt(0))+
      '</span><div><h2>'+esc(p.name)+'</h2>'+small([p.role,p.company,p.city].filter(Boolean).join(' / '))+'</div></div><div class="wb-row">'+
      pill(...personStatus[p.state])+profileTag(p.profile)+'</div></div>'+section('',facts([
        ['人才 ID',plain(p.id)],['当前画像版本',plain(p.version?'v'+p.version:null)],['授权可见简历',plain(p.sources.length+' 份')]
      ])));
    const panels={
      overview:()=>personOverview(p),
      profile:()=>p.profile==='READY'?profileDimensions(p):sheet(section('画像状态',note('当前暂无可用于匹配的就绪画像。','warn'))),
      resumes:()=>personResumesPanel(p),
      ability:()=>capabilityPanel(p)
    };
    drawer(p.name+' · 人才详情',p.id,[['overview','完整档案'],['profile','人才画像'],['resumes','关联简历 '+p.sources.length],['ability','职能族能力卡']],
      tab,'person',[id],(['overview','resumes'].includes(tab)?'':stats)+(panels[tab]||panels.overview)(),
      press('编辑人才档案','editPerson',[id])+
      press(p.state==='FROZEN'?'恢复人才':'冻结人才','personState',[id]));
    if(tab==='overview')requestAnimationFrame(()=>{
      const body=document.getElementById('modal-body');
      if(body?.querySelector('.person-overview-layout'))body.scrollTop=0;
    });
  }
  function personAvatarPreview(id){
    const p=person(id);
    if(!p){toast('人才头像暂不可查看');return;}
    const age=p.age===null?'年龄待确认':p.age+'岁';
    modal(p.name+' · 头像',[p.role,p.city].filter(Boolean).join(' · '),'<div class="candidate-avatar-preview"><div class="candidate-avatar-large" aria-hidden="true">'+
      esc(p.name.charAt(0))+'</div><h3>'+esc(p.name)+'</h3><p>'+plain(p.gender||'未声明')+' · '+plain(age)+' · '+plain(p.city)+'<br>'+plain(p.education?.degree)+' · '+
      plain(p.education?.school)+'</p></div>',true);
    document.getElementById('overlay')?.classList.add('avatar-preview-backdrop');
    document.getElementById('modal')?.classList.add('avatar-preview-modal');
  }
  function editPerson(id){
    const p=person(id);
    if(!p){toast('人才记录暂不可编辑');return;}
    const sourceField=p.sources.length?choices('source','依据简历',p.sources.map(r=>[r.id,r.file]),p.primary?.id):
      '<div class="wb-wide">'+note('暂无关联简历，本次更正将作为人工维护信息记录。')+'</div>';
    replaceDrawer(()=>drawer('更正人才事实或意向',p.name+' / '+id,[],'','',[],sheet(form('savePerson',[id,p.version],
      '<div class="wb-form-grid">'+input('city','当前城市',p.city)+input('title','期望职位',p.intent?.title)+input('expectedCity','期望城市',p.intent?.city)+
      input('validUntil','意向有效截止日','','date')+sourceField+
      input('reason','更正理由','','text','required')+'</div>','提交更正'))));
  }
  function personState(id){
    const p=person(id);
    if(!p)return;
    const target=p.state==='FROZEN'?'ACTIVE':'FROZEN';
    replaceDrawer(()=>drawer(target==='FROZEN'?'冻结人才':'恢复人才',p.name,[],'','',[],sheet(form('setPersonState',[id,target],
      note(target==='FROZEN'?'冻结后停止参与发现和推荐。具备管理权限的专员仍可查看详情。':'恢复后按当前合法来源重建画像。')+
      input('reason','操作原因','','text','required'),target==='FROZEN'?'确认冻结':'确认恢复'))));
  }
  function savePerson(data,id,version){
    const p=person(id);
    const sourceValid=!p?.sources.length||p.sources.some(r=>r.id===read(data,'source'));
    if(!p||p.version!==version||!sourceValid){toast('资料已更新，请重新核对');return;}
    const intent={...p.intent,title:read(data,'title'),city:read(data,'expectedCity'),validUntil:read(data,'validUntil')};
    const intentChanged=intent.title!==(p.intent?.title||'')||intent.city!==(p.intent?.city||'');
    if(intentChanged&&!intent.validUntil){toast('更正意向时请填写有效截止日');return;}
    if(intentChanged&&Date.parse(intent.validUntil+'T23:59:59')<Date.now()){toast('意向有效期不能早于当前日期');return;}
    const city=read(data,'city');
    if(!intentChanged&&city===p.city){toast('请填写要更正的内容');return;}
    personChanges.set(id,{...personChanges.get(id),city,intent,sourceId:read(data,'source')||p.sourceId||p.primary?.id,reason:read(data,'reason'),profile:'STALE',version});
    refreshPersonAvailability(id);replaceDrawer(()=>personView(id,'profile'));redraw();toast('更正已受理，画像重建中');
    queueProfileRebuild(id);
  }

  function queueProfileRebuild(id){
    const frozenChange=personChanges.get(id);
    setTimeout(()=>{
      if(personChanges.get(id)!==frozenChange||person(id)?.state!=='ACTIVE')return;
      const available=linked(id).length>0;
      personChanges.set(id,{...frozenChange,profile:available?'READY':'PENDING',
        version:available?frozenChange.version+1:frozenChange.version});
      if(['people','j2p'].includes(state.page))redraw();
      if(document.getElementById('modal-title')?.textContent===person(id)?.name+' · 人才详情'&&
        document.querySelector('#modal-body .drawer-tabs button.active')?.textContent==='人才画像'){
        replaceDrawer(()=>personView(id,'profile'));
      }
    },850);
  }

  const jobStates={DRAFT:['草稿','warn'],OPEN:['开放','ok'],PAUSED:['暂停','warn'],CLOSED:['关闭','neutral']};
  const jobDims=[
    ['业务与职责',['业务目标','任务与交付','职能与责任级别','行业与业务场景']],
    ['任职资格',['技能与实践','资历与资质']],
    ['岗位供给',['工作地点与方式','时间与可用性','薪酬与用工','组织与协作']],
    ['解释与缺口',['吸引点与迁移空间','缺口与冲突']]
  ];
  const rule = (field,description,value,priority='MUST') => ({field,description,value,priority});
  const jobRecord = (id,titleText,company,city,owner,status,details,requirements,source='手工录入')=>{
    const seed={version:1,title:titleText,text:details,city,company,requirements,weights:[...weights],source,sourceFile:'',quality:'PASS',at:'2026-11-23 09:12'};
    return {id,title:titleText,owner,status,version:1,stateVersion:1,current:status==='DRAFT'?null:seed,
      draft:status==='DRAFT'?seed:null,history:status==='DRAFT'?[]:[seed],draftPreview:null,processing:'COMPLETE'};
  };
  const jobData=[
    jobRecord('J-240318','资深数据产品经理','星桥科技','上海','林晓','OPEN',
      '星桥科技数据智能中心。负责指标体系和数据平台的需求分析，推动产品交付及验收。\n上海办公。工作经验不少于5年，本科及以上，具备数据产品或平台产品经历，SQL 或开放 API 实践优先。',
      [rule('years','工作年限至少 5 年',5),rule('degree','本科及以上',3),rule('intentCity','可接受上海办公','上海'),rule('role','数据产品或平台产品经历','产品'),rule('skill','SQL 实践优先','SQL','SHOULD'),rule('skill','开放 API 实践优先','开放API','SHOULD')]),
    jobRecord('J-240327','高级推荐算法工程师','星桥科技','杭州','许清','OPEN',
      '在杭州负责推荐召回与排序，交付算法方案及离线评测报告。具备 5 年以上经验，掌握 PyTorch，硕士优先。',
      [rule('years','工作年限至少 5 年',5),rule('skill','能使用 PyTorch','PyTorch'),rule('intentCity','可接受杭州办公','杭州'),rule('degree','硕士优先',4,'SHOULD')],'文件上传'),
    jobRecord('J-240301','平台产品负责人','北辰科技','上海','林晓','DRAFT',
      '面向开放平台，负责伙伴接入与 API 规划。工作经验不少于8年，上海办公。开放 API 项目经验优先。',
      [rule('years','工作年限至少 8 年',8),rule('intentCity','可接受上海办公','上海'),rule('skill','有开放 API 实践优先','开放API','SHOULD')],'文件上传'),
    jobRecord('J-240218','用户研究专家','青禾消费','上海','赵敏','PAUSED',
      '上海用户体验团队，负责研究计划、用户访谈及研究报告。需要五年工作经验，定性研究经验优先。',
      [rule('years','工作年限至少 5 年',5),rule('skill','定性研究经验优先','定性研究','SHOULD')]),
    jobRecord('J-240112','数据分析师','北辰科技','苏州','林晓','CLOSED',
      '完成数据看板及分析报告，要求数据分析经历，SQL 优先。',
      [rule('role','数据分析经历','数据分析'),rule('skill','SQL 优先','SQL','SHOULD')])
  ];
  const jobUploads=[];
  const job = id=>jobData.find(x=>x.id===id);
  const jobKind = {PASS:['通过','ok'],REVIEW:['待复核','warn'],PENDING:['待评估','warn']};
  const locateJobVersion = j=>j.current||j.draft;
  const confirmedLabel = j=>j.current?pill('确认版 v'+j.current.version,'ok'):pill('未确认','warn');
  function jobsPage(){
    const f=keys.jobs;
    const all=jobData.filter(j=>{const v=locateJobVersion(j);return (has(j.title,f.query)||has(j.id,f.query)||has(v?.company,f.query))&&
      (!f.owner||j.owner===f.owner)&&has(v?.city,f.city)&&(!f.portrait||(f.portrait==='confirmed'?!!j.current:!!j.draft))&&has(v?.source,f.source)});
    const rows=all.filter(j=>f.tab==='all'||j.status===f.tab);
    const pageRows=paginateList('jobs',rows).rows;
    const tabs=tabRow('jobs','tab',[['all','全部职位'],...Object.entries(jobStates).map(([id,v])=>[id,v[0]])]
      .map(([id,label])=>[id,label,all.filter(j=>id==='all'||j.status===id).length]),f.tab);
    const quick='<input class="input wb-search" name="query" aria-label="搜索职位" placeholder="职位名称 / 职位 ID / 企业" value="'+esc(f.query)+'">'+
      '<select class="select" name="owner" aria-label="负责人">'+[['','全部负责人'],...[...new Set(jobData.map(j=>j.owner))].map(x=>[x,x])]
        .map(([id,label])=>option(id,label,f.owner)).join('')+'</select>';
    const advanced='<div class="wb-filter-grid"><label>办公城市<select class="select" name="city">'+[['','全部城市'],...[...new Set(jobData.map(j=>locateJobVersion(j)?.city).filter(Boolean))].map(x=>[x,x])].map(([id,label])=>option(id,label,f.city)).join('')+'</select></label>'+
      '<label>岗位画像<select class="select" name="portrait">'+[['','全部画像'],['confirmed','已有确认版'],['draft','存在工作稿']].map(([id,label])=>option(id,label,f.portrait)).join('')+'</select></label>'+
      '<label>职位来源<select class="select" name="source">'+[['','全部来源'],...[...new Set(jobData.map(j=>locateJobVersion(j)?.source).filter(Boolean))].map(x=>[x,x])].map(([id,label])=>option(id,label,f.source)).join('')+'</select></label></div>';
    const chips=[["query","关键词",f.query],["owner","负责人",f.owner],["city","办公城市",f.city],
      ["portrait","岗位画像",f.portrait==='confirmed'?'已有确认版':f.portrait==='draft'?'存在工作稿':''],["source","职位来源",f.source]]
      .filter(x=>x[2]).map(([key,label,value])=>({key,label,value}));
    const controls=filters('jobs',filterBar('jobs',quick,advanced,chips));
    return page('职位管理',press('岗位解析任务','jobTasks')+press('上传岗位文件','jobIngest',['UPLOAD'])+press('录入职位','jobIngest',['MANUAL'],'primary'),
      sheet(tabs+controls+table(['职位','办公城市','招聘状态','岗位画像 / 版本','负责人','来源','更新时间','操作'],
        pageRows.map(j=>{
          const v=locateJobVersion(j);
          return [link(j.title,'job',[j.id])+small([j.id,v?.company].filter(Boolean).join(' / ')),
            dataMark(v?.city,'cyan'),pill(...jobStates[j.status]),confirmedLabel(j)+(j.draft?small('待确认草稿 v'+j.draft.version):''),
            dataMark(j.owner,'purple'),dataMark(v?.source,'blue'),dataMark((j.draft||j.current)?.at,'neutral'),
            link('查看详情','job',[j.id])+(j.status==='OPEN'&&j.current?' / '+link('以岗找人','matchJob',[j.id]):'')];
        }),'没有符合筛选条件的职位','','jobs')+paginationComponent('jobs',rows.length)));
  }
  function extractedRules(text){
    const rules=[];
    const years=text.match(/(\d{1,2})\s*年/);
    if(years)rules.push(rule('years','工作年限至少 '+years[1]+' 年',Number(years[1])));
    if(/本科及以上/.test(text))rules.push(rule('degree','本科及以上',3));
    if(/硕士优先/.test(text))rules.push(rule('degree','硕士优先',4,'SHOULD'));
    for(const skill of ['SQL','PyTorch','开放API']){
      const key=skill.replace('API',' *API');
      if(new RegExp(key,'i').test(text))rules.push(rule('skill',skill+' 实践',skill,/优先/.test(text)?'SHOULD':'MUST'));
    }
    return rules;
  }
  function jobIngest(kind){
    drawer(kind==='UPLOAD'?'上传岗位文件':'录入职位','',[],'','',[],sheet(form('newJob',[kind],
      (kind==='UPLOAD'?'<label>岗位文件<input name="file" type="file" accept=".pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt,.md,.html,.htm,.mht,.mhtml,.png,.jpg,.jpeg" required></label>':'')+
      '<div class="wb-form-grid">'+input('title','职位名称','','text',kind==='MANUAL'?'required':'')+input('city','办公城市')+
      input('company','公司')+input('owner','负责人','','text','required')+'</div>'+
      (kind==='MANUAL'?textarea('jd','岗位原文','','required'):note('文字文件可在本地演示拆岗。其他格式显示受理和待解析状态。')),
      '提交接入')));
  }
  async function submitJob(formElement,kind){
    const file=new FormData(formElement).get('file');
    if(kind==='UPLOAD'&&(!file?.name||file.size===0)){toast('请选择非空岗位文件');return;}
    if(file?.name&&!/\.(pdf|docx?|xlsx?|pptx?|txt|md|html?|mhtml?|png|jpe?g)$/i.test(file.name)){toast('当前格式无法接入');return;}
    if(file?.size>50_000_000){toast('该文件超过 50 MB');return;}
    const titleText=read(formElement,'title');
    const owner=read(formElement,'owner');
    if(!owner||(kind==='MANUAL'&&!titleText)){toast('请填写接入所需的职位名称或负责人');return;}
    let text=read(formElement,'jd');
    if(kind==='UPLOAD'){
      const run={id:'JP-'+(101+jobUploads.length),name:file.name,state:'PENDING',at:changedAt(),units:[]};
      jobUploads.unshift(run);
      replaceDrawer(()=>jobTasks());
      if(/\.(txt|md)$/i.test(file.name)){
        try { text=(await file.text()).trim(); } catch { run.state='FAILED'; }
        if(text){
          const chunks=[...text.matchAll(/^职位\s*[:：]\s*(.+)\s*$/gm)];
          const blocks=chunks.length?chunks.map((chunk,i)=>({
            title:chunk[1].trim(),text:text.slice(chunk.index+chunk[0].length,chunks[i+1]?.index??text.length).trim()
          })):[{title:titleText,text}];
          for(const block of blocks){
            const usableUnit=!!(block.title&&block.text);
            const item={title:block.title||'岗位名称待核',state:usableUnit?'PASS':'REVIEW',jobId:null};
            if(usableUnit)item.jobId=appendJobDraft(block.title,block.text,owner,formElement,'文件上传',file.name);
            run.units.push(item);
          }
          run.state='COMPLETE';
        } else if(run.state==='PENDING')run.state='FAILED';
        redraw();
        if(document.getElementById('modal-title')?.textContent==='岗位解析任务')replaceDrawer(()=>jobTasks());
      }
      toast('已受理岗位文件');
      return;
    }
    const id=appendJobDraft(titleText,text,owner,formElement,'手工录入');
    redraw();replaceDrawer(()=>jobView(id,'source'));toast('已受理职位资料');
  }
  function appendJobDraft(titleText,text,owner,element,source,filename=''){
    const id='J-'+(250001+jobData.length);
    const j=jobRecord(id,titleText,read(element,'company'),read(element,'city'),owner,'DRAFT',text,extractedRules(text),source);
    j.draft.sourceFile=filename;
    j.draft.at=changedAt();
    jobData.unshift(j);
    return id;
  }
  function jobTasks(){
    const labels={PENDING:['排队中','warn'],COMPLETE:['已完成','ok'],FAILED:['解析失败','bad']};
    drawer('岗位解析任务','',[],'','',[],sheet(table(['任务','岗位文件','解析状态','受理时间','操作'],jobUploads.map(run=>[
      plain(run.id),plain(run.name),pill(...labels[run.state]),plain(run.at),link('查看结果','jobTask',[run.id])
    ]),'暂无已受理的岗位文件')));
  }
  function jobTask(id){
    const run=jobUploads.find(x=>x.id===id);
    if(!run)return;
    drawer(run.name+' · 解析结果',run.id,[],'','',[],sheet(section('岗位单元',run.state==='PENDING'?
      note('原件已受理，等待解析结果。') : run.state==='FAILED'?note('文件没有可用正文，请检查原件后重新上传。','warn'):
      table(['岗位','抽取质量','工作稿'],run.units.map(unit=>[plain(unit.title),pill(...jobKind[unit.state]),unit.jobId?link('查看工作稿','job',[unit.jobId,'source']):plain(null)])))));
  }
  function jobProfile(j,v){
    const lines=[
      '',v.text.split(/[。；\n]/).find(line=>/负责|完成|交付/.test(line))||'',v.title,'',
      v.requirements.filter(r=>r.field==='skill').map(r=>r.description).join('、'),
      v.requirements.filter(r=>['years','degree'].includes(r.field)).map(r=>r.description).join('、'),
      v.city,'','','','',v.quality==='REVIEW'?'有待核对的规则':''
    ];
    let index=0;
    return jobDims.map(([layer,dims])=>sheet(section(layer,table(['维度','已知事实或缺口'],
      dims.map(d=>{const value=lines[index++];return [plain(d),value?plain(value):pill('未知','neutral')];}))))).join('');
  }
  function jobRevisionPanel(j){
    const cats={MUST:'必须满足',SHOULD:'优先',EXCLUDE:'排除',IGNORE:'忽略'};
    const v=j.draft;
    if(!v)return sheet(section('当前确认版',table(['要求','优先级'],j.current.requirements.map(r=>[plain(r.description),plain(cats[r.priority])]),'无已确认要求')))+
      sheet(section('匹配权重',facts(matchAxes.map((k,i)=>[k,plain(j.current.weights[i]+'%')]))));
    const vRules=v.requirements.map((r,i)=>'<div class="wb-rule-row"><div>'+title(r.description)+
      small(r.field==='intentCity'?'岗位供给选项':'原 JD 候选')+'</div>'+
      '<select class="select" name="rule-'+i+'" aria-label="'+esc(r.description)+'">'+Object.entries(cats).map(([k,label])=>option(k,label,r.priority)).join('')+'</select></div>').join('');
    const settings='<div class="wb-form-grid">'+matchAxes.map((label,i)=>input('weight-'+i,label+'权重（%）',v.weights[i],'number','required min="0" max="50"')).join('')+'</div>';
    const preview=j.draftPreview&&sheet(section('规则预览',note(j.draftPreview.pass?'校验通过，可确认岗位画像。':'仍有阻断，修订后重新预览。',j.draftPreview.pass?'':'warn')+
      (j.draftPreview.issues.length?'<ul>'+j.draftPreview.issues.map(x=>'<li>'+esc(x)+'</li>').join('')+'</ul>':'')+
      (j.draftPreview.pass?press('确认画像','confirmJob',[j.id,j.version],'primary'):'')));
    return sheet(section('待确认要求',small('调整候选项时保留原 JD 来源，预览后再确认。'))+
      form('previewJob',[j.id,j.version],(vRules||note('当前原文中没有可确认的结构化要求。'))+settings,'运行规则预览'))+
      (preview||'');
  }
  function previewJob(element,id,version){
    const j=job(id);
    if(!j?.draft||j.version!==version){toast('草稿已有更新，请重新核对');return;}
    const w=matchAxes.map((_,i)=>Number(read(element,'weight-'+i)));
    const requirements=j.draft.requirements.map((r,i)=>({...r,priority:read(element,'rule-'+i)}));
    const issues=[];
    if(w.reduce((a,b)=>a+b,0)!==100)issues.push('七项权重合计必须为 100%。');
    if(j.draft.quality!=='PASS'||!j.draft.text)issues.push('原文或抽取质量仍待核对。');
    j.draftPreview={pass:issues.length===0,issues,weights:w,requirements,version};
    j.draft.weights=w;
    j.draft.requirements=requirements;
    replaceDrawer(()=>jobView(id,'rules'));
  }
  function confirmJob(id,version){
    const j=job(id);
    if(!j?.draft||!j.draftPreview?.pass||j.version!==version||j.draftPreview.version!==version)return;
    j.current={...j.draft,requirements:j.draftPreview.requirements.filter(x=>x.priority!=='IGNORE'),version:j.draft.version+1,at:changedAt()};
    j.history.unshift(j.current);
    j.title=j.current.title;j.version++;j.stateVersion++;j.draft=null;j.draftPreview=null;
    invalidateSession(id);redraw();replaceDrawer(()=>jobView(id,'versions'));toast('岗位画像已确认，招聘状态保持原样');
  }
  function changeJobState(id,target){
    const j=job(id);
    if(!j?.current||j.status===target)return;
    replaceDrawer(()=>drawer('变更招聘状态',j.title,[],'','',[],sheet(form('setJobStatus',[id,target,j.version],
      note(jobStates[j.status][0]+' → '+jobStates[target][0])+input('reason','变更原因','','text','required'),'确认'+jobStates[target][0]))));
  }
  function editJob(id,reparse=false){
    const j=job(id);
    const v=j&&(j.draft||j.current);
    if(!v)return;
    if(reparse) {
      j.processing=v.text?'COMPLETE':'PENDING';
      j.draft={...v,version:Math.max(j.current?.version||0,v.version)+1,quality:v.text?'PASS':'PENDING',at:changedAt()};
      j.version++;j.draftPreview=null;
      redraw();replaceDrawer(()=>jobView(id,'source'));toast('已建立独立解析尝试');return;
    }
    replaceDrawer(()=>drawer('修订岗位原文',j.title,[],'','',[],sheet(form('saveJob',[id,j.version],
      '<div class="wb-form-grid">'+input('title','职位名称',v.title,'text','required')+input('city','办公城市',v.city)+input('company','公司',v.company)+
      input('reason','修订原因','','text','required')+textarea('jd','岗位原文',v.text,'required')+'</div>','保存为新草稿'))));
  }
  function saveJob(element,id,expected){
    const j=job(id);
    if(!j||j.version!==expected){toast('版本已更新，请重新打开');return;}
    const base=j.draft||j.current;
    const text=read(element,'jd');
    j.draft={...base,version:base.version+1,title:read(element,'title'),city:read(element,'city'),company:read(element,'company'),
      requirements:text===base.text?base.requirements:extractedRules(text),text,quality:'PASS',at:changedAt()};
    j.processing='COMPLETE';j.version++;j.draftPreview=null;
    if(!j.current)j.title=j.draft.title;
    redraw();replaceDrawer(()=>jobView(id,'source'));toast('已保存草稿');
  }
  function jobView(id,tab='profile'){
    const j=job(id);
    if(!j)return;
    const active=j.draft||j.current;
    const quality=jobKind[active.quality];
    const panels={
      profile:()=>jobProfile(j,active),
      source:()=>sheet(section('岗位原文',active.text?'<pre class="wb-jd">'+esc(active.text)+'</pre>':note('该附件等待解析。可修订草稿，录入已核对的原文。','warn'))+
        section('抽取候选',table(['要求','来源'],active.requirements.map(r=>[plain(r.description),plain('岗位原文')]),'暂无已抽取的要求')))+
        sheet(section('单件质量报告',facts([
          ['解析状态',pill(j.processing==='PENDING'?'排队中':'已完成',j.processing==='PENDING'?'warn':'ok')],
          ['质量结论',pill(...quality)],['来源',plain(active.sourceFile||active.source)]
        ]))),
      rules:()=>jobRevisionPanel(j),
      versions:()=>sheet(section('版本记录',table(['岗位版本','状态','来源','保存时间'],[
        ...(j.draft?[[plain('v'+j.draft.version),pill('待确认','warn'),plain(j.draft.source),plain(j.draft.at)]]:[]),
        ...j.history.map((v,i)=>[plain('v'+v.version),pill(i?'历史':'当前确认版',i?'neutral':'ok'),plain(v.source),plain(v.at)])
      ])))+((j.current&&j.draft)?sheet(section('当前版与草稿','<div class="wb-version-grid"><div>'+title('当前确认版 v'+j.current.version)+
        '<pre class="wb-jd">'+esc(j.current.text)+'</pre></div><div>'+title('待确认草稿 v'+j.draft.version)+
        '<pre class="wb-jd">'+esc(j.draft.text)+'</pre></div></div>')):'')
    };
    const top=sheet('<div class="wb-hero"><div><h2>'+esc(active.title)+'</h2>'+small([active.company,active.city,j.owner].filter(Boolean).join(' / '))+
      '</div><div class="wb-row">'+pill(...jobStates[j.status])+confirmedLabel(j)+'</div></div>'+
      section('',facts([['职位 ID',plain(j.id)],['当前确认版',plain(j.current?'v'+j.current.version:null)],['待确认草稿',plain(j.draft?'v'+j.draft.version:null)]])));
    const actions=press('修订 JD','editJob',[id])+press('重新解析','editJob',[id,true])+
      (j.current? j.status==='OPEN'?press('暂停','jobState',[id,'PAUSED'])+press('关闭职位','jobState',[id,'CLOSED'])+
        press('以岗找人','matchJob',[id],'primary'):press('开放职位','jobState',[id,'OPEN'],'primary')+
        (j.status==='PAUSED'?press('关闭职位','jobState',[id,'CLOSED']):''):'');
    drawer(j.title+' · 职位详情',id,[['profile','岗位画像'],['source','原文与质量'],['rules','要求与权重'],['versions','版本与差异']],
      tab,'job',[id],top+(panels[tab]||panels.profile)(),actions);
  }

  const recommendationStates={RUNNING:['运行中','ok'],PAUSED:['已暂停','warn'],CLOSED:['已关闭','neutral']};
  const qualification={ELIGIBLE:['已满足','ok'],NEEDS_REVIEW:['待核','warn'],HELD:['待补齐','warn'],INELIGIBLE:['不符合','bad']};
  const actionsText={PENDING:'待定',REJECT:'排除',SHORTLIST:'入选',CANCEL:'撤销'};
  const channels=[['结构条件','按岗位必要条件检索'],['原词检索','命中职责和技术专名'],['同义扩展','补充审核通过的等价词'],
    ['相关扩展','发现相邻行业和职能'],['语义召回','发现表达不同的相近经历'],['新画像补偿','补足尚未更新的画像投影'],['范围续扫','按预算继续排查']];
  const sessions=[];
  let activeSessionId='';
  let demoSeeded=false;
  let nextActionId=1;
  const degreeValue = x=>({大专:2,本科:3,硕士:4,博士:5})[x]||null;
  function evaluationFor(j,p,requirements){
    const knownRules=requirements.filter(r=>r.priority!=='IGNORE').map(r=>{
      let val=null;
      if(r.field==='years')val=p.years===null?null:Number(p.years)>=r.value;
      if(r.field==='degree')val=degreeValue(p.education?.degree)===null?null:degreeValue(p.education?.degree)>=r.value;
      if(r.field==='intentCity')val=p.intent?.city&&(!p.intent.validUntil||Date.parse(p.intent.validUntil+'T23:59:59')>=Date.now())?has(p.intent.city,r.value)?true:null:null;
      if(r.field==='role')val=p.work.length?p.work.some(({item})=>has(item[2],r.value)):null;
      if(r.field==='skill')val=p.skills.some(x=>has(x,r.value))?true:null;
      if(r.priority==='EXCLUDE'&&val!==null)val=!val;
      return {...r,decision:val===null?'UNKNOWN':val?'PASS':'FAIL'};
    });
    const mandatory=knownRules.filter(r=>['MUST','EXCLUDE'].includes(r.priority));
    const group=mandatory.some(r=>r.decision==='FAIL')?'INELIGIBLE':mandatory.some(r=>r.decision==='UNKNOWN')?'NEEDS_REVIEW':'ELIGIBLE';
    const roleScore=p.work.length?(p.work.some(({item})=>/数据产品|平台产品|推荐算法|用户研究/.test(item[2])&&
      ((j.title.includes('产品')&&item[2].includes('产品'))||(j.title.includes('算法')&&item[2].includes('算法'))||(j.title.includes('研究')&&item[2].includes('研究'))))?1:0.35):null;
    const skillRules=knownRules.filter(r=>r.field==='skill');
    const skillScore=skillRules.some(r=>r.decision==='PASS')?1:null;
    const axes=[null,roleScore,skillScore,p.years===null?null:Math.min(1,Number(p.years)/8),j.current.city&&p.city?
      (j.current.city===p.city?1:0.25):null,p.intent?.city&&j.current.city?(has(p.intent.city,j.current.city)?1:null):null,null];
    const covered=j.current.weights.reduce((sum,w,i)=>sum+(axes[i]===null?0:w),0)/100;
    const rawScore=j.current.weights.reduce((sum,w,i)=>sum+(axes[i]??0)*w,0);
    return {checks:knownRules, group, axes, coverage:covered, rawScore:covered?Math.round(rawScore/covered):null,
      score:covered?Math.round(rawScore):null, rankable:covered>=0.60, personId:p.id, profileVersion:p.version};
  }
  const usable = j=>j?.status==='OPEN'&&!!j.current;
  const visiblePerson=c=>{
    const p=c&&person(c.personId);
    return p?.state==='ACTIVE'&&p.profile==='READY'&&p.version===c.profileVersion ? p:null;
  };
  const session=()=>sessions.find(x=>x.id===activeSessionId);
  const forJob = id=>sessions.filter(s=>s.jobId===id);
  const statusOf = a=>a?.kind||'';
  const terminal = a=>a?.effective&&['REJECT','SHORTLIST'].includes(statusOf(a));
  const candidatesOf=(s,j)=>peopleRecords().filter(p=>p.state==='ACTIVE'&&p.profile==='READY').map((p,i)=>({
    ...evaluationFor(j,p,j.current.requirements), id:s.id+'-'+(i+1), admission:0, pool:'RESERVE',
    version:1, routes:[p.skills.length?'原词检索':'结构条件',...(p.work.length?['结构条件']:[])].filter((x,i,a)=>a.indexOf(x)===i), latest:null
  })).sort((a,b)=>(b.score??-1)-(a.score??-1)||a.personId.localeCompare(b.personId));
  function makeSession(j,capacity,recall,depth,review){
    const s={id:'REC-'+(101+sessions.length),jobId:j.id,jobTitle:j.title,jobVersion:j.current.version,stateVersion:j.stateVersion,
      version:1,reportRevision:1,state:'RUNNING',stale:false,capacity,recall,depth,review,refill:'IDLE',progress:depth==='COMPLETE'?'RUNNING':'PARTIAL',
      candidates:[],history:[],admission:0};
    const ranked=candidatesOf(s,j);
    const take=depth==='COMPLETE'?Math.min(ranked.length,24):recall==='BROAD'?32:24;
    s.unchecked=ranked.slice(take);
    admitCandidates(s,ranked.slice(0,take));
    sessions.unshift(s);
    activeSessionId=s.id;
    fillWindow(s);
    if(depth==='COMPLETE')completeScan(s);
    return s;
  }
  function admitCandidates(s,added){
    for(const c of added){
      if(!visiblePerson(c))c.pool='STALE';
      else if(forJob(s.jobId).some(prior=>prior.id!==s.id&&prior.candidates.some(x=>x.personId===c.personId&&
        (terminal(x.latest)||(x.latest?.kind==='PENDING'&&prior.state!=='CLOSED'&&!prior.stale&&x.pool==='WINDOW')))))c.pool='SUPPRESSED';
      s.candidates.push(c);
    }
  }
  function fillWindow(s){
    if(s.state!=='RUNNING'||s.stale)return;
    let free=s.capacity-s.candidates.filter(x=>x.pool==='WINDOW').length;
    const available=s.candidates.filter(c=>c.pool==='RESERVE'&&visiblePerson(c));
    for(const group of ['ELIGIBLE','NEEDS_REVIEW']){
      if(group==='NEEDS_REVIEW'&&s.review==='HIDE')break;
      for(const c of available.filter(c=>c.group===group&&(group!=='ELIGIBLE'||c.rankable))){
        if(free<=0)break;
        c.pool='WINDOW';c.admission=++s.admission;free--;
      }
    }
    s.refill='IDLE';
  }
  function scheduleRefill(s){
    if(s.state!=='RUNNING'||s.stale)return;
    s.refill='QUEUED';
    const version=s.version;
    setTimeout(()=>{
      if(s.state!=='RUNNING'||s.version!==version||s.stale)return;
      fillWindow(s);
      if(state.page==='j2p')redraw();
    },350);
  }
  function completeScan(s){
    const version=s.version;
    setTimeout(()=>{
      if(s.state!=='RUNNING'||version!==s.version||s.stale)return;
      admitCandidates(s,s.unchecked);s.unchecked=[];
      s.progress='SCOPE_EXHAUSTED';s.reportRevision++;fillWindow(s);
      if(state.page==='j2p')redraw();
    },450);
  }
  function invalidateSession(id){
    for(const s of forJob(id)){
      s.stale=true;s.refill='BLOCKED';s.version++;s.reportRevision++;
    }
  }
  function refreshPersonAvailability(id){
    for(const s of sessions){
      const affected=s.candidates.find(c=>c.personId===id);
      if(!affected||visiblePerson(affected))continue;
      affected.pool='STALE';affected.version++;
      s.reportRevision++;scheduleRefill(s);
    }
  }
  const recommendModes=[['PRECISE','精准匹配'],['BROAD','加宽召回']];
  function recommendStart(j){
    if(!usable(j)){toast('请先确认并开放职位');return;}
    drawer('创建推荐会话',j.title+' / 确认版 v'+j.current.version,[],'','',[],sheet(form('startSession',[j.id,j.stateVersion],
      '<div class="wb-form-grid">'+choices('recall','召回模式',recommendModes,'PRECISE')+
      choices('depth','搜索深度',[['FAST','快速推荐'],['COMPLETE','完整核验']],'FAST')+
      choices('review','待核候选',[['SEPARATE','单独展示'],['HIDE','隐藏']],'SEPARATE')+
      input('capacity','窗口容量',500,'number','required min="1" max="500"')+'</div>'+
      note('加宽召回沿用当前已确认的硬条件。完整核验使用独立预算，可先处理已确认的候选。'),'开始推荐')));
  }
  function sessionControls(s){
    if(s.stale||s.state==='CLOSED')return '';
    return (s.state==='RUNNING'?press('暂停会话','sessionCommand',[s.id,'PAUSE']):press('恢复会话','sessionCommand',[s.id,'RESUME']))+
      (s.state==='RUNNING'&&s.progress==='PARTIAL'?press('继续核验','sessionCommand',[s.id,'CONTINUE']):'')+
      press('关闭会话','sessionCommand',[s.id,'CLOSE']);
  }
  function updateSession(id,action){
    const s=sessions.find(x=>x.id===id);
    if(!s||s.stale||s.state==='CLOSED')return;
    s.version++;
    if(action==='PAUSE'){s.state='PAUSED';s.refill='BLOCKED';if(s.progress==='RUNNING')s.progress='PARTIAL';}
    if(action==='RESUME'){s.state='RUNNING';scheduleRefill(s);}
    if(action==='CLOSE'){s.state='CLOSED';s.refill='BLOCKED';
      for(const c of s.candidates.filter(x=>x.pool==='WINDOW'))c.pool='RESERVE';}
    if(action==='CONTINUE'){s.progress='RUNNING';completeScan(s);}
    redraw();
  }
  const stageSummary=s=>{
    const eligible=s.candidates.filter(c=>c.group==='ELIGIBLE');
    const live=eligible.filter(visiblePerson);
    const formal=live.filter(c=>c.rankable);
    return {eligible,live,formal,inWindow:formal.filter(c=>c.pool==='WINDOW'),
      ready:formal.filter(c=>c.pool==='RESERVE'),processed:formal.filter(c=>c.pool==='RELEASED'),
      suppressed:formal.filter(c=>c.pool==='SUPPRESSED')};
  };
  function matchFunnel(s){
    const {eligible,live,formal,inWindow,ready,processed,suppressed}=stageSummary(s);
    const exact=s.progress==='SCOPE_EXHAUSTED'&&!s.stale;
    const phases=[
      ['硬条件已通过',eligible.length,exact?'同一冻结范围已完成核验':'已确认下界，范围仍在核验','hard'],
      ['本轮取用',eligible.length,'按人才 ID 去重；去除多路重复命中','hard'],
      ['当前有效',live.length,(eligible.length-live.length)+' 人资料状态已变化','live'],
      ['正式可推荐',formal.length,(live.length-formal.length)+' 人覆盖待补或评分未完成','formal'],
      ['当前窗口',inWindow.length,ready.length+' 位候补 / '+processed.length+' 位已处理 / '+suppressed.length+' 位历史抑制','window']
    ];
    return section('推荐漏斗',note((exact?'精确计数':'已确认下界')+' / 报告修订 '+s.reportRevision)+
      '<div class="wb-stack" style="margin-top:12px">'+phases.map(([name,n,detail,code])=>'<div class="wb-lane"><div class="wb-subhead"><strong>'+
        esc(name)+' '+n+' 人</strong>'+link('查看明细','trace',[s.id,code,s.reportRevision])+'</div>'+small(detail)+
        '<div class="wb-flow-meter"><span style="width:'+Math.min(100,100*n/Math.max(1,eligible.length))+'%"></span></div></div>').join('')+'</div>');
  }
  function matchHistory(s){
    return table(['人才','处理决定','状态','时间','理由','操作'],[...s.history].reverse().map(a=>{
      const c=s.candidates.find(x=>x.id===a.candidateId);
      const p=visiblePerson(c);
      return [p?nameCell(p):plain('资料不可用'),plain(actionsText[a.kind]),pill(a.effective?'有效':'已失效',a.effective?'info':'neutral'),
        plain(a.at),plain(a.reason),a.effective&&a.kind!=='CANCEL'&&p&&s.state!=='CLOSED'&&!s.stale?link('撤销','candidateAction',[s.id,c.id,'CANCEL']):plain(null)];
    }),'暂无处理记录');
  }
  function radar(axes){
    const n=axes.length;
    const point=(i,s=1)=>[155+Math.sin(i*2*Math.PI/n)*90*s,118-Math.cos(i*2*Math.PI/n)*90*s];
    const path=scale=>axes.map((_,i)=>point(i,scale).join(',')).join(' ');
    const results=axes.map((value,i)=>value===null?null:point(i,value));
    const guide=axes.map((_,i)=>{const [x,y]=point(i);return '<line x1="155" y1="118" x2="'+x+'" y2="'+y+'" stroke="#ccd9eb"/>';}).join('');
    const labels=matchAxes.map((axis,i)=>{const [x,y]=point(i,1.18);return '<text x="'+x+'" y="'+(y+4)+'" text-anchor="middle" fill="#435875" font-size="11">'+esc(axis)+'</text>';}).join('');
    const trace=results.map((p,i)=>p&&results[(i+1)%n]?'<line x1="'+p[0]+'" y1="'+p[1]+'" x2="'+results[(i+1)%n][0]+'" y2="'+results[(i+1)%n][1]+'" stroke="#1c66ca" stroke-width="2.5"/>':'').join('');
    const dots=results.map(p=>p?'<circle cx="'+p[0]+'" cy="'+p[1]+'" r="4" fill="#155fc4"/>':'').join('');
    return '<svg viewBox="0 0 310 246" role="img" aria-label="七维匹配，未知维度断开">'+[.25,.5,.75,1].map(s=>
      '<polygon points="'+path(s)+'" fill="none" stroke="#d9e4f1"/>').join('')+guide+trace+dots+labels+'</svg>';
  }
  function candidateView(sId,cId){
    const s=sessions.find(x=>x.id===sId);
    const c=s?.candidates.find(x=>x.id===cId);
    const p=c&&visiblePerson(c);
    if(!p){toast('当前资料暂不可查看');return;}
    const j=job(s.jobId);
    if(s.stale||!usable(j)){toast('岗位版本已变化，请使用新的推荐会话');return;}
    const summary='<div class="wb-candidate-snapshot">'+section('匹配摘要',facts([
      ['资格判定',pill(...qualification[c.group])],['排序分',plain(c.score)],['已知项得分',plain(c.rawScore)],
      ['可计算覆盖',plain(Math.round(c.coverage*100)+'%')],['人才画像',plain('v'+c.profileVersion)],['召回路径',tags(c.routes)]
    ]))+section('七维匹配','<div class="wb-radar">'+radar(c.axes)+'<p class="wb-radar-note">未知维度保留为空</p></div>')+'</div>';
    const checks=table(['要求','优先级','判定'],c.checks.map(({description,priority,decision})=>
      [plain(description),plain(({MUST:'必需',SHOULD:'优先',EXCLUDE:'排除'})[priority]),pill(...({PASS:['满足','ok'],FAIL:['不满足','bad'],UNKNOWN:['待核','warn']})[decision])]),'无已确认要求');
    const scores=table(['维度','分项','权重'],matchAxes.map((axis,i)=>[plain(axis),plain(c.axes[i]===null?'未知':Math.round(c.axes[i]*100)),plain(j.current.weights[i]+'%')]));
    drawer(p.name+' · 人岗匹配',s.jobTitle+' / 确认版 v'+s.jobVersion,[],'','',[],
      sheet(summary)+sheet(section('硬性条件与优先项',checks))+sheet(section('维度与权重',scores)),press('查看人才档案','person',[p.id]));
  }

  const candidateReady=(s,c)=>c&&visiblePerson(c)&&!s.stale&&s.state!=='CLOSED'&&c.pool==='WINDOW';
  function candidateAction(sId,cId,kind){
    const s=sessions.find(x=>x.id===sId);
    const c=s?.candidates.find(x=>x.id===cId);
    if(!s||!c||s.stale||s.state==='CLOSED'||!visiblePerson(c))return;
    if(kind!=='CANCEL'&&!candidateReady(s,c))return;
    if(kind==='SHORTLIST'&&(c.group!=='ELIGIBLE'||!c.rankable))return;
    if(kind==='PENDING'||kind==='SHORTLIST'){submitAction(s,c,kind,'');return;}
    drawer(kind==='CANCEL'?'撤销处理':'排除候选',person(c.personId).name,[],'','',[],sheet(form('decideCandidate',[sId,cId,kind,c.version,c.latest?.id||null],
      choices('reason','处理原因',kind==='CANCEL'?[['操作纠正','操作纠正'],['重新核对','重新核对']]:[['条件不合适','条件不合适'],['证据不足','证据不足'],['岗位意向不符','岗位意向不符']],'')+
      textarea('details','补充说明','','maxlength="512"'),'确认'+actionsText[kind])));
  }
  function submitAction(s,c,kind,reason){
    if(kind==='CANCEL'){
      if(!c.latest?.effective||c.latest.kind==='CANCEL')return;
      c.latest.effective=false;
      if(c.pool==='RELEASED')c.pool='RESERVE';
    }else{
      if(c.latest?.kind===kind&&c.latest.effective)return;
      if(c.latest)c.latest.effective=false;
      if(kind!=='PENDING')c.pool='RELEASED';
    }
    const a={id:'ACT-'+nextActionId++,candidateId:c.id,kind,reason,effective:true,at:changedAt()};
    c.latest=a;c.version++;s.history.push(a);s.reportRevision++;
    if(kind!=='PENDING')scheduleRefill(s);
    redraw();toast('已'+actionsText[kind]);
  }
  function relaxPreview(id){
    const j=job(id);
    if(!usable(j))return;
    const rules=j.current.requirements.filter(r=>r.priority==='MUST'&&r.field!=='intentCity');
    if(!rules.length){toast('当前版本没有可预览的必需条件');return;}
    drawer('条件放宽预览',j.title+' / 确认版 v'+j.current.version,[],'','',[],sheet(form('previewRelax',[id,j.current.version],
      choices('ruleIndex','将一项必需条件改为优先',rules.map(r=>[j.current.requirements.indexOf(r),r.description]),j.current.requirements.indexOf(rules[0]))+
      input('reason','变更理由','','text','required')+
      note('预览仅比较两种判定。需要采用新条件时，请在职位管理确认并发布新版本。'),'比较条件')));
  }
  function previewRelax(element,id,version){
    const j=job(id);
    if(!usable(j)||j.current.version!==version||!read(element,'reason'))return;
    const index=Number(read(element,'ruleIndex'));
    const base=j.current.requirements[index];
    if(base?.priority!=='MUST'||base.field==='intentCity')return;
    const proposed=j.current.requirements.map((r,i)=>i===index?{...r,priority:'SHOULD'}:r);
    const changes=peopleRecords().filter(p=>p.state==='ACTIVE'&&p.profile==='READY').map(p=>
      [p,evaluationFor(j,p,j.current.requirements).group,evaluationFor(j,p,proposed).group]).filter(x=>x[1]!==x[2]);
    replaceDrawer(()=>drawer('条件放宽预览',j.title,[],'','',[],sheet(section('预览差异',
      facts([['原要求',plain(base.description)],['调整',plain('必须满足 → 优先')],['变更理由',plain(read(element,'reason'))]])+
      table(['人才','原判定','拟议判定'],changes.map(([p,a,b])=>[nameCell(p),pill(...qualification[a]),pill(...qualification[b])]),'当前样例范围内暂无资格变化'))),press('返回会话','close')));
  }
  function matchPage(){
    if(!demoSeeded){
      demoSeeded=true;
      if(usable(job(keys.j2p.job)))makeSession(job(keys.j2p.job),1,'PRECISE','FAST','SEPARATE');
    }
    const f=keys.j2p;
    const j=job(f.job);
    const s=session()?.jobId===f.job?session():forJob(f.job)[0];
    const sessionList=forJob(f.job);
    const select='<div class="wb-toolbar"><label for="wb-job-choice">推荐职位</label><select id="wb-job-choice" class="select" data-wb-change="selectJob">'+
      jobData.map(x=>option(x.id,x.title+' / '+jobStates[x.status][0],f.job)).join('')+'</select>'+
      (sessionList.length?'<label for="wb-session-choice">推荐会话</label><select id="wb-session-choice" class="select" data-wb-change="selectSession">'+
        sessionList.map(x=>option(x.id,x.id+(x.stale?' / 已失效':''),s?.id)).join('')+'</select>':'')+'</div>';
    const header=sheet(select);
    const start=press('创建推荐会话','startRecommendation',[f.job],'primary',!usable(j));
    if(!s)return page('以岗找人',start,header+sheet(usable(j)?empty('该职位暂无推荐会话','创建会话后查看候选、漏斗与处理记录。'):
      empty('职位当前不可推荐','请在职位管理确认岗位画像并开放职位。')));
    const stale=s.stale||!usable(j);
    const tab=f.tab;
    const valid=s.candidates.filter(c=>visiblePerson(c));
    const occupancy=stale||s.state==='CLOSED'?0:valid.filter(c=>c.pool==='WINDOW').length;
    const metrics='<div class="wb-metrics">'+[['在窗人才',occupancy+' / '+s.capacity,'含待定和在窗待核'],
      ['已确认可推荐',stageSummary(s).formal.length, s.progress==='SCOPE_EXHAUSTED'?'所选样例范围已核验':'范围仍在核验'],
      ['补位状态',s.refill==='QUEUED'?'排队中':s.refill==='BLOCKED'?'已停止':'—','']].map(([k,v,n])=>
      '<div><span>'+esc(k)+'</span><b>'+esc(stale?'—':v)+'</b>'+(n?'<p class="wb-metric-note">'+esc(n)+'</p>':'')+'</div>').join('')+'</div>';
    const tabs=tabRow('j2p','tab',[['window','当前窗口'],['pool','候选复查'],['history','处理记录'],['funnel','推荐漏斗']],tab);
    let body;
    if(tab==='history')body=matchHistory(s);
    else if(stale)body=section('',note('岗位已关闭、暂停或确认版发生变化。当前会话保留历史，重新开放后可创建新会话。','warn'));
    else if(tab==='funnel')body=matchFunnel(s);
    else {
      const groups=tab==='pool'?Object.entries(qualification):Object.entries(qualification).slice(0,2);
      const group=!groups.some(([id])=>id===f.group)?'ELIGIBLE':f.group;
      const rows=valid.filter(c=>c.group===group&&(tab==='pool'||c.pool==='WINDOW')).sort((a,b)=>tab==='window'?a.admission-b.admission:(b.score??0)-(a.score??0));
      body=tabRow('j2p','group',groups.map(([id,[label]])=>[id,label,valid.filter(c=>c.group===id&&(tab==='pool'||c.pool==='WINDOW')).length]),group)+
        table(['人才','最近任职','资格','排序分 / 覆盖','命中通道','操作'],rows.map(c=>{
          const p=person(c.personId);
          const allowed=tab==='window'&&candidateReady(s,c);
          return [nameCell(p),latestRoleCell(p),pill(...qualification[c.group]),dataMark(c.score,'indigo')+small('覆盖 '+Math.round(c.coverage*100)+'%'),
            tags(c.routes),link('匹配详情','candidate',[s.id,c.id])+(allowed?'<div class="wb-row" style="margin-top:5px">'+
            (c.latest?.kind==='PENDING'?pill('待定','warn'):link('待定','candidateAction',[s.id,c.id,'PENDING']))+
            link('排除','candidateAction',[s.id,c.id,'REJECT'])+
            (c.group==='ELIGIBLE'&&c.rankable?link('入选','candidateAction',[s.id,c.id,'SHORTLIST']):'')+'</div>':'')];
        }),tab==='window'?'当前窗口暂无该组候选':'暂无该组复查记录','','j2p');
    }
    const controls=sheet(section('会话状态',pill(...recommendationStates[s.state])+ (stale?pill('输入已变化','bad'):'')+
      small('确认版 v'+s.jobVersion+' / '+(s.recall==='BROAD'?'加宽召回':'精准匹配'))+
      '<div class="wb-row" style="margin-top:10px">'+sessionControls(s)+'</div>')+
      section('规则查看',press('条件放宽预览','relaxPreview',[j.id],'',stale))+
      section('召回通道','<details><summary>查看七路用途</summary>'+channels.map(([n,d])=>'<p>'+title(n,d)+'</p>').join('')+'</details>'));
    return page('以岗找人',start,header+'<div class="wb-columns">'+sheet(
      '<div class="wb-hero"><div><h2>'+esc(s.jobTitle)+'</h2>'+small(s.id+' / 岗位确认版 v'+s.jobVersion)+'</div>'+
      link('查看职位','job',[s.jobId])+'</div>'+metrics+tabs+body)+controls+'</div>');
  }
  function trace(sId,phase,revision){
    const s=sessions.find(x=>x.id===sId);
    if(!s||s.reportRevision!==revision||s.stale){toast('报告修订已变化，请刷新');return;}
    const groups=stageSummary(s);
    const rows=({hard:groups.eligible,live:groups.live,formal:groups.formal,window:groups.inWindow})[phase]||[];
    drawer('漏斗明细','报告修订 '+revision,[],'','',[],sheet(table(['人才','资格','当前去向'],rows.map(c=>{
      const p=visiblePerson(c);
      return [p?nameCell(p):plain('资料不可用'),pill(...qualification[c.group]),plain(({RESERVE:'候补',WINDOW:'在窗',RELEASED:'已处理',SUPPRESSED:'历史抑制',STALE:'已失效'})[c.pool])];
    }),'该阶段暂无可查看明细')));
  }

  const datasetCatalog=[
    {id:'DS-K12',name:'知识关系与消歧集',type:11,split:'TEST',count:160,version:3},
    {id:'DS-R01',name:'简历解析与字段金标',type:1,split:'TEST',count:120,version:2},
    {id:'DS-J01',name:'岗位要求与拆岗金标',type:6,split:'TEST',count:96,version:2},
    {id:'DS-M01',name:'以岗找人资格与排序集',type:8,split:'VALIDATION',count:90,version:4},
    {id:'DS-Q01',name:'解析质量评分器错例集',type:2,split:'TEST',count:80,version:1}
  ];
  const evalTypes={1:'简历解析',2:'质量评分器',3:'人才归属',4:'人才画像',5:'人才能力评分',6:'岗位解析',7:'岗位画像',
    8:'以岗找人',10:'人才库检索',11:'知识体系',12:'推荐窗口',13:'治理撤权'};
  const evalState={PENDING:['排队中','warn'],RUNNING:['运行中','info'],COMPLETE:['已完成','ok'],FAILED:['执行失败','bad'],CANCELLED:['已取消','neutral']};
  const evalGate={PASS:['通过','ok'],FAIL:['未通过','bad'],INCONCLUSIVE:['证据不足','warn']};
  const evalReview={PENDING:['待审查','warn'],APPROVED:['已批准','ok'],REJECTED:['已拒绝','bad']};
  const frozen=(version,dataset)=>({version,seed:20261123,split:dataset.split,maxCases:dataset.count,deadline:300});
  const demoEvaluations=[
    {id:'EV-152',type:11,dataset:datasetCatalog[0],target:frozen('K14',datasetCatalog[0]),state:'COMPLETE',gate:'PASS',review:'PENDING',validity:'VALID',
      version:1,at:'2026-11-24 09:15',done:160,measure:['关系判定准确率',159,160],diff:null},
    {id:'EV-151',type:11,dataset:datasetCatalog[0],target:frozen('K12',datasetCatalog[0]),state:'COMPLETE',gate:'PASS',review:'APPROVED',validity:'VALID',
      version:2,at:'2026-11-23 10:12',done:160,measure:['关系判定准确率',158,160],reviewer:'独立评审',diff:null},
    {id:'EV-150',type:11,dataset:datasetCatalog[0],target:frozen('K13',datasetCatalog[0]),state:'COMPLETE',gate:'FAIL',review:'PENDING',validity:'VALID',
      version:1,at:'2026-11-23 09:30',done:160,measure:['关系判定准确率',151,160],diff:['K-012','相似产品错误当作等价产品','RELATED','EQUIVALENT']},
    {id:'EV-149',type:1,dataset:datasetCatalog[1],target:frozen('parser-v3',datasetCatalog[1]),state:'COMPLETE',gate:'INCONCLUSIVE',review:'PENDING',validity:'VALID',
      version:1,at:'2026-11-22 17:00',done:120,measure:['字段覆盖率',114,120],diff:['R-041','扫描件关键数字样本覆盖不足','需核对数字','缺少可比样本']}
  ];
  const evalRecord=id=>demoEvaluations.find(x=>x.id===id);
  const releaseCases=[
    {id:'K14',name:'招聘领域词表 v14',state:'DRAFT',owner:'陈露',at:'2026-11-24 09:00'},
    {id:'K13',name:'招聘领域词表 v13',state:'DRAFT',owner:'陈露',at:'2026-11-23 09:00'},
    {id:'K12',name:'招聘领域词表 v12',state:'ACTIVE',owner:'陈露',at:'2026-11-22 18:00'}
  ];
  const termData=[
    {alias:'K8s',concept:'Kubernetes',kind:'技能',context:'容器编排',state:'等价词',source:'Kubernetes 概念文档'},
    {alias:'PM',concept:'产品经理 / 项目经理',kind:'职位与职能',context:'结合交付任务与工作语境',state:'待消歧',source:'职业分类大典'},
    {alias:'液奶渠道',concept:'乳制品渠道销售',kind:'企业与行业',context:'同一任职段需有产品线和渠道职责',state:'待审核',source:'已授权业务线资料'},
    {alias:'ALB',concept:'应用型负载均衡',kind:'技能',context:'阿里云产品',state:'已归一',source:'阿里云负载均衡文档'},
    {alias:'指标治理',concept:'待核定',kind:'技能',context:'数据产品与数据治理经历',state:'待识别',source:'已授权术语样例'}
  ];
  const relationData=[
    ['K8s','Kubernetes','等价','容器编排语境','Kubernetes 概念文档','已审核'],
    ['应用型负载均衡','负载均衡','上位','阿里云产品语境，保留产品约束','阿里云负载均衡文档','已审核'],
    ['饮料渠道销售','乳制品渠道销售','相关','仅扩召，继续核对业务线','已授权业务线资料','待审核'],
    ['项目管理','产品管理','可迁移','仅表示部分任务相近','职业分类大典','待审核']
  ];
  const knowledgeSources=[
    ['职业分类大典','职位与职能','有效','2026-10-21'],
    ['国民经济行业分类','企业与行业','有效','2026-11-10'],
    ['已授权业务线资料','企业与行业','待复查','2026-11-20'],
    ['Kubernetes 概念文档','技能','有效','2026-11-21'],
    ['阿里云负载均衡文档','技能','有效','2026-11-21']
  ];
  const linkedEvaluations=id=>demoEvaluations.filter(e=>e.type===11&&e.target.version===id);
  const approved=e=>e&&e.state==='COMPLETE'&&e.validity==='VALID'&&e.gate==='PASS'&&e.review==='APPROVED';
  const statuses={DRAFT:['草稿','warn'],REVIEWED:['已审核','info'],PUBLISHED:['已发布','ok'],ACTIVE:['生效中','ok'],RETIRED:['已退役','neutral'],REVOKED:['已撤回','bad']};
  function knowledgePage(){
    const k=keys.knowledge;
    const tabs=tabRow('knowledge','tab',[['terms','概念与别名'],['relations','关系审核'],['sources','知识来源'],['releases','发布包']],k.tab);
    const stateOptions=k.tab==='terms'?[...new Set(termData.map(x=>x.state))]:k.tab==='relations'?[...new Set(relationData.map(x=>x.at(-1)))]:
      k.tab==='sources'?[...new Set(knowledgeSources.map(x=>x[2]))]:[...new Set(releaseCases.map(x=>statuses[x.state][0]))];
    const quick='<input name="query" class="input wb-search" aria-label="查找知识" placeholder="按术语、关系或来源查找" value="'+esc(k.query)+'">';
    const advanced='<div class="wb-filter-grid">'+(k.tab==='terms'?'<label>知识分类<select class="select" name="kind">'+
      ['','企业与行业','职位与职能','技能'].map(s=>option(s,s||'全部分类',k.kind)).join('')+'</select></label>':'')+
      '<label>数据状态<select class="select" name="state">'+['',...stateOptions].map(s=>option(s,s||'全部状态',k.state)).join('')+'</select></label></div>';
    const chips=[["query","关键词",k.query],["kind","知识分类",k.tab==='terms'?k.kind:""],["state","数据状态",k.state]]
      .filter(x=>x[2]).map(([key,label,value])=>({key,label,value}));
    const toolbar=filters('knowledge',filterBar('knowledge',quick,advanced,chips));
    let result;
    if(k.tab==='terms')result=table(['术语 / 别名','标准概念','分类','适用语境','状态','操作'],termData.filter(x=>(!k.kind||x.kind===k.kind)&&
      has([x.alias,x.concept,x.source].join(' '),k.query)&&has(x.state,k.state)).map(x=>[title(x.alias),plain(x.concept),dataMark(x.kind,'purple'),plain(x.context),
        pill(x.state,x.state.startsWith('待')?'warn':'ok'),link('查看','term',[termData.indexOf(x)])]),'没有符合条件的术语','','knowledgeTerms');
    else if(k.tab==='relations')result=table(['起点','终点','关系','适用语境','来源','审核状态'],relationData.filter(x=>has(x.join(' '),k.query)&&has(x.at(-1),k.state)).map(row=>
      [plain(row[0]),plain(row[1]),dataMark(row[2],'indigo'),plain(row[3]),dataMark(row[4],'blue'),pill(row.at(-1),row.at(-1)==='已审核'?'ok':'warn')]),'没有符合条件的关系','','knowledgeRelations');
    else if(k.tab==='sources')result=table(['来源','使用方向','状态','最后复查'],knowledgeSources.filter(x=>has(x.join(' '),k.query)&&has(x[2],k.state)).map(x=>
      [title(x[0]),dataMark(x[1],'purple'),pill(x[2],x[2]==='有效'?'ok':'warn'),dataMark(x[3],'neutral')]),'没有符合条件的来源','','knowledgeSources');
    else result=table(['发布包','状态','回归报告','更新人','更新时间','操作'],releaseCases.filter(r=>has(r.name+' '+r.id,k.query)&&has(statuses[r.state][0],k.state)).map(r=>{
      const report=linkedEvaluations(r.id).find(approved)||linkedEvaluations(r.id)[0];
      return [link(r.name,'release',[r.id])+small(r.id),pill(...statuses[r.state]),report?link(report.id,'eval',[report.id])+small(evalGate[report.gate]?.[0]||'待完成'):plain(null),
        dataMark(r.owner,'purple'),dataMark(r.at,'neutral'),link('查看详情','release',[r.id])];
    }),'没有符合条件的发布包','','knowledgeReleases');
    return page('知识库运营',k.tab==='releases'?press('创建知识草稿','newRelease',[],'primary'):'',
      sheet(tabs+toolbar+result));
  }
  function releaseView(id){
    const r=releaseCases.find(x=>x.id===id);
    if(!r)return;
    const reports=linkedEvaluations(id);
    const gate=reports.find(approved);
    const footer=(r.state==='DRAFT'?
      press('发起回归评测','newEvaluation',[11,id])+press('确认审核','releaseAction',[id,'review'],'primary',!gate):'')+
      (r.state==='REVIEWED'?press('发布知识包','releaseAction',[id,'publish'],'primary',!gate):'')+
      (r.state==='PUBLISHED'?press('激活运行配置','releaseAction',[id,'activate'],'primary',!gate):'');
    drawer(r.name,id,[],'','',[],sheet(section('发布状态',pill(...statuses[r.state])+(!gate&&r.state==='DRAFT'?
      note('当前版本需要通过回归并获得独立审查批准，才可审核发布。','warn'):'')+
      facts([['发布包',plain(r.id)],['更新时间',plain(r.at)],['更新人',plain(r.owner)]])))+
      sheet(section('回归报告',table(['运行','状态','门禁','独立审查'],reports.map(e=>[link(e.id,'eval',[e.id]),pill(...evalState[e.state]),
        e.gate?pill(...evalGate[e.gate]):plain(null),pill(...evalReview[e.review])]),'暂无该版本的回归报告'))),footer);
  }
  function evalGateBadge(e){
    return e.gate?pill(...evalGate[e.gate]):plain(null);
  }
  function evaluationPage(){
    const f=keys.evaluation;
    const rows=demoEvaluations.filter(e=>(!f.type||e.type===Number(f.type))&&
      (!f.query||has([e.id,evalTypes[e.type],e.dataset.name,e.target.version].join(' '),f.query))&&
      (!f.gate||e.gate===f.gate)&&(!f.review||e.review===f.review));
    const display=rows.filter(e=>f.tab==='all'||f.tab===e.state);
    const pageRows=paginateList('evaluation',display).rows;
    const tabs=tabRow('evaluation','tab',[['all','全部运行'],...Object.entries(evalState).map(([id,v])=>[id,v[0]])].map(([id,label])=>
      [id,label,rows.filter(r=>id==='all'||id===r.state).length]),f.tab);
    const quick='<input class="input wb-search" name="query" aria-label="搜索评测" placeholder="运行 ID / 数据集 / 目标版本" value="'+esc(f.query)+'">'+
      '<select class="select" name="type" aria-label="评测类型">'+[['','全部评测类型'],...Object.entries(evalTypes)].map(([id,label])=>option(id,label,f.type)).join('')+'</select>';
    const advanced='<div class="wb-filter-grid"><label>门禁结论<select class="select" name="gate">'+[['','全部门禁'],...Object.entries(evalGate).map(([id,value])=>[id,value[0]])].map(([id,label])=>option(id,label,f.gate)).join('')+'</select></label>'+
      '<label>审查状态<select class="select" name="review">'+[['','全部审查'],...Object.entries(evalReview).map(([id,value])=>[id,value[0]])].map(([id,label])=>option(id,label,f.review)).join('')+'</select></label></div>';
    const chips=[["query","关键词",f.query],["type","评测类型",f.type?evalTypes[f.type]:""],["gate","门禁",f.gate?evalGate[f.gate]?.[0]:""],["review","审查",f.review?evalReview[f.review]?.[0]:""]]
      .filter(x=>x[2]).map(([key,label,value])=>({key,label,value}));
    const bar=filters('evaluation',filterBar('evaluation',quick,advanced,chips));
    return page('评测中心',press('创建评测运行','newEvaluation',[],'primary'),sheet(tabs+bar+table(
      ['评测运行','冻结数据集','目标版本','执行状态','门禁','审查','创建时间','操作'],
      pageRows.map(e=>[
        link(evalTypes[e.type],'eval',[e.id])+small(e.id),title(e.dataset.name,'v'+e.dataset.version+' / '+e.target.split),
        dataMark(e.target.version,'indigo'),pill(...evalState[e.state])+small(e.done+' / '+e.target.maxCases+' 例'),
        evalGateBadge(e),pill(...evalReview[e.review]),dataMark(e.at,'neutral'),link('查看','eval',[e.id])
      ]),'暂无符合条件的评测运行','','evaluation')+paginationComponent('evaluation',display.length)));
  }
  function newEvaluation(type=1,version=''){
    const pick=type?datasetCatalog.filter(d=>d.type===type):datasetCatalog;
    const domains=version?pick:datasetCatalog;
    if(!domains.length){toast('当前没有可用的冻结数据集');return;}
    replaceDrawer(()=>drawer('创建评测运行','',[],'','',[],sheet(form('launchEvaluation',[version],
      '<div class="wb-form-grid">'+choices('dataset','冻结数据集',domains.map(d=>[d.id,d.name+' v'+d.version+'（'+d.count+' 例）']),pick[0]?.id)+
      input('target','目标版本',version,'text',version?'readonly required':'required')+
      input('baseline','基线版本')+input('seed','随机种子',20261123,'number','required min="0"')+
      input('maxCases','最大样本数','','number','min="1"')+input('deadline','时限（秒）',300,'number','required min="1"')+
      '</div>','启动评测'))));
  }
  function launchEvaluation(element,fixed){
    const data=datasetCatalog.find(d=>d.id===read(element,'dataset'));
    if(!data)return;
    const maxCases=Number(read(element,'maxCases')||data.count);
    const target=read(element,'target');
    const baseline=read(element,'baseline');
    if(!target||/^(latest|current)$/i.test(target)||fixed&&target!==fixed){toast('请指定固定的目标版本');return;}
    if(maxCases>data.count){toast('样本上限不能超过冻结范围');return;}
    if(baseline===target){toast('基线与目标不能是同一个版本');return;}
    const id='EV-'+(200+demoEvaluations.length);
    const e={id,type:data.type,dataset:data,target:{...frozen(target,data),maxCases,baseline,seed:Number(read(element,'seed')),deadline:Number(read(element,'deadline'))},
      state:'PENDING',validity:'VALID',gate:null,review:'PENDING',at:changedAt(),version:1,done:0,diff:null};
    demoEvaluations.unshift(e);
    redraw();replaceDrawer(()=>evaluationView(id));
    setTimeout(()=>{if(e.state==='PENDING'){e.state='RUNNING';e.version++;refreshEval(e);}},250);
    setTimeout(()=>{
      if(e.state!=='RUNNING')return;
      e.state='COMPLETE';e.version++;e.done=e.target.maxCases;
      const known=demoEvaluations.find(x=>x!==e&&x.type===e.type&&x.target.version===target&&x.state==='COMPLETE'&&x.measure);
      e.gate=e.done===data.count?(known?.gate||'INCONCLUSIVE'):'INCONCLUSIVE';
      e.measure=e.done===data.count?known?.measure:null;
      e.diff=known?.diff;
      refreshEval(e);
    },1450);
    toast('已创建冻结评测运行');
  }
  function refreshEval(e){
    if(state.page==='evaluation'||state.page==='knowledge')redraw();
    if(document.getElementById('modal-title')?.textContent===e.id+' · 评测报告'){
      const active=document.querySelector('#modal-body .drawer-tabs button.active')?.dataset.args;
      replaceDrawer(()=>evaluationView(e.id,active?JSON.parse(active).at(-1):'overview'));
    }
  }
  function evaluationView(id,tab='overview'){
    const e=evalRecord(id);
    if(!e)return;
    const data=e.dataset;
    const measure=e.measure;
    const summary=sheet(section('运行与门禁',facts([
      ['执行状态',pill(...evalState[e.state])],['门禁结论',evalGateBadge(e)],
      ['独立审查',pill(...evalReview[e.review])+(e.reviewer?small(e.reviewer):'')],['评测类型',plain(evalTypes[e.type])],['有效性',plain(e.validity==='VALID'?'有效':'已失效')],
      ['处理进度',plain(e.done+' / '+e.target.maxCases+' 例')]
    ])));
    const panels={
      overview:()=>sheet(section('冻结输入',facts([
        ['目标版本',plain(e.target.version)],['对照基线',plain(e.target.baseline)],['数据集',plain(data.name+' v'+data.version)],
        ['数据划分',plain(e.target.split==='TEST'?'测试集':'验证集')],['随机种子',plain(e.target.seed)],['时限',plain(e.target.deadline+' 秒')]
      ])))+sheet(section('评测指标',measure?table(['指标','命中 / 分母','数值'],[[plain(measure[0]),plain(measure[1]+' / '+measure[2]),plain((100*measure[1]/measure[2]).toFixed(1)+'%')]]):
        note(e.state==='COMPLETE'?'当前版本缺少可用于放行的评测证据。':'报告将在运行结束后显示。'))),
      slices:()=>sheet(section('切片结果',measure?table(['数据范围','样本量','结论'],[[plain(data.name),plain(measure[2]),evalGateBadge(e)]]):note('暂无可查看的切片结论。'))),
      cases:()=>sheet(section('失败与差异样本',e.diff?table(['样本','原因','金标','实际'],[e.diff.map(plain)]):note('暂无已公开的差异样本。'))),
    };
    const asking=['PENDING','RUNNING'].includes(e.state);
    const footer=(asking?press('取消运行','reviewEvaluation',[id,'cancel']):'')+
      (e.state==='COMPLETE'&&e.review==='PENDING'?press('拒绝报告','reviewEvaluation',[id,'reject'])+
        press('批准报告','reviewEvaluation',[id,'approve'],'primary',e.gate!=='PASS'||e.validity!=='VALID'):'');
    drawer(id+' · 评测报告',data.name,[['overview','报告摘要'],['slices','分层切片'],['cases','失败样本']],tab,'eval',[id],
      summary+(panels[tab]||panels.overview)(),footer);
  }

  function reviewEvaluation(id,kind){
    const e=evalRecord(id);
    if(!e)return;
    const names={cancel:'取消评测运行',approve:'批准报告',reject:'拒绝报告'};
    replaceDrawer(()=>drawer(names[kind],id,[],'','',[],sheet(form('decideEvaluation',[id,kind,e.version],
      (kind!=='cancel'?note('依据本次冻结输入及报告指纹，由独立评审完成审查。'):'')+
      input('reason','原因','','text','required'),'确认'+names[kind]))));
  }
  function decideEvaluation(element,id,kind,version){
    const e=evalRecord(id);
    const reason=read(element,'reason');
    if(!e||e.version!==version||!reason){toast('评测状态已更新，请重新核对');return;}
    if(kind==='cancel'&&['PENDING','RUNNING'].includes(e.state))e.state='CANCELLED';
    else if(kind==='approve'&&e.state==='COMPLETE'&&e.gate==='PASS'&&e.validity==='VALID'&&e.review==='PENDING')e.review='APPROVED';
    else if(kind==='reject'&&e.state==='COMPLETE'&&e.review==='PENDING')e.review='REJECTED';
    else return;
    e.reason=reason;e.version++;
    if(kind!=='cancel'){e.reviewer='独立评审';e.reviewedAt=changedAt();}
    redraw();replaceDrawer(()=>evaluationView(id));toast(kind==='cancel'?'运行已取消':'审查结果已保存');
  }
  function newRelease(){
    drawer('创建知识草稿','',[],'','',[],sheet(form('saveRelease',[],
      '<div class="wb-form-grid">'+input('id','发布包标识','','text','required pattern="[A-Za-z][A-Za-z0-9_-]{1,39}"')+
      input('name','发布包名称','','text','required')+choices('baseline','复制来源与概念关系',releaseCases.filter(r=>['ACTIVE','PUBLISHED'].includes(r.state)).map(r=>[r.id,r.name]),'K12')+
      input('reason','创建原因','','text','required')+'</div>','保存草稿')));
  }
  function releaseAction(id,kind){
    const r=releaseCases.find(x=>x.id===id);
    if(!r)return;
    const name={review:'审核知识草稿',publish:'发布知识包',activate:'激活运行配置'}[kind];
    const gate=linkedEvaluations(id).find(approved);
    if(!gate){toast('该版本还没有通过并获批准的独立评测');return;}
    replaceDrawer(()=>drawer(name,r.name,[],'','',[],sheet(form('decideRelease',[id,kind,gate.id],
      note('依据回归报告 '+gate.id+'，目标版本 '+id)+input('reason','操作原因','','text','required'),'确认'+name))));
  }
  function decideRelease(element,id,kind,reportId){
    const r=releaseCases.find(x=>x.id===id);
    const e=evalRecord(reportId);
    if(!r||e?.target.version!==id||!approved(e)||!read(element,'reason')){toast('回归门禁未通过');return;}
    if(kind==='review'&&r.state==='DRAFT')r.state='REVIEWED';
    else if(kind==='publish'&&r.state==='REVIEWED')r.state='PUBLISHED';
    else if(kind==='activate'&&r.state==='PUBLISHED'){
      for(const prev of releaseCases.filter(x=>x.state==='ACTIVE'))prev.state='PUBLISHED';
      r.state='ACTIVE';
    }else return;
    r.at=changedAt();r.reportId=reportId;
    redraw();replaceDrawer(()=>releaseView(id));
  }

  const moveTableColumn = (tableId,column,direction) => {
    const count=tableWidths[tableId]?.length||0,order=tableOrder(tableId,count),from=order.indexOf(Number(column));
    if(from<0)return;
    const to=Math.max(0,Math.min(order.length-1,from+direction));
    if(to===from)return;
    order.splice(to,0,order.splice(from,1)[0]);saveTableOrder(tableId,order);redraw();
    setTimeout(()=>document.querySelector('.wb-column-head[data-wb-table="'+tableId+'"][data-wb-column="'+column+'"]')?.focus(),0);
  };
  const resetTableColumns = tableId => { delete tableLayouts[tableId];saveTableLayouts();redraw();toast('字段顺序与列宽已恢复默认'); };
  const viewActions={
    close:()=>closeModal(),
    resumeReview:()=>{setResumeStatusTab('待复核');navigate('resumes');},
    page:(key,p)=>{keys[key].page=p;redraw();},
    filterValue:(view,key,value)=>{keys[view][key]=value;if(view==='knowledge'&&key==='tab'){keys.knowledge.kind='';keys.knowledge.state='';}keys[view].page=0;if(['people','jobs','evaluation'].includes(view))paginationState(view).page=1;redraw();},
    toggleAdvanced:view=>{keys[view].advanced=!keys[view].advanced;redraw();},
    clearFilter:(view,key)=>{if(key in keys[view])keys[view][key]='';keys[view].page=0;if(['people','jobs','evaluation'].includes(view))paginationState(view).page=1;redraw();},
    clearPeopleSelection:()=>{selectedPeople.clear();redraw();},
    exportPeople:()=>toast('已创建人才清单导出任务'),
    resetColumns:resetTableColumns,
    reset:view=>{
      const f=keys[view];
      for(const key of Object.keys(f))if(!['tab','mode','page'].includes(key))f[key]=key==='advanced'?false:'';
      f.page=0;if(['people','jobs','evaluation'].includes(view))paginationState(view).page=1;redraw();
    },
    person:personView, personAvatar:personAvatarPreview, editPerson, personState, resume:id=>openResume(id),
    job:jobView, jobIngest, jobTasks, jobTask, editJob, confirmJob, jobState:changeJobState,
    matchJob:id=>{
      while(document.getElementById('overlay').classList.contains('show'))closeModal();
      keys.j2p.job=id;keys.j2p.tab='window';keys.j2p.group='ELIGIBLE';activeSessionId=forJob(id)[0]?.id||'';navigate('j2p');
    },
    startRecommendation:id=>recommendStart(job(id)), sessionCommand:updateSession, candidate:candidateView, candidateAction, trace, relaxPreview,
    term:index=>{
      const x=termData[index];
      if(!x)return;
      drawer(x.alias+' · 术语详情',x.kind,[],'','',[],sheet(section('',facts([
        ['规范概念',plain(x.concept)],['状态',pill(x.state,x.state.startsWith('待')?'warn':'ok')],
        ['语境',plain(x.context)],['来源',plain(x.source)]
      ]))));
    },
    eval:evaluationView, newEvaluation, reviewEvaluation,
    release:releaseView, newRelease, releaseAction
  };
  const formActions={
    filter:(element,name)=>{
      const f=keys[name];
      for(const key of new FormData(element).keys())if(key in f)f[key]=read(element,key);
      f.page=0;if(['people','jobs','evaluation'].includes(name))paginationState(name).page=1;redraw();
    },
    savePerson,
    setPersonState:(element,id,target)=>{
      const p=person(id);
      if(!p||!read(element,'reason')||p.state===target)return;
      personChanges.set(id,{...personChanges.get(id),state:target,profile:target==='ACTIVE'?'STALE':p.profile,
        version:p.version,reason:read(element,'reason')});
      refreshPersonAvailability(id);
      redraw();replaceDrawer(()=>personView(id));toast(target==='ACTIVE'?'已恢复，画像等待重建':'人才已冻结');
      if(target==='ACTIVE')queueProfileRebuild(id);
    },
    newJob:submitJob, saveJob, previewJob, previewRelax,
    setJobStatus:(element,id,target,version)=>{
      const j=job(id);
      if(!j?.current||j.version!==version||!read(element,'reason'))return;
      j.status=target;j.version++;j.stateVersion++;invalidateSession(id);
      redraw();replaceDrawer(()=>jobView(id));toast('招聘状态已更新');
    },
    startSession:(element,id,version)=>{
      const j=job(id);
      const capacity=Number(read(element,'capacity'));
      if(!usable(j)||j.stateVersion!==version){toast('岗位确认版或招聘状态已变化');return;}
      if(!Number.isInteger(capacity)||capacity<1||capacity>500)return;
      makeSession(j,capacity,read(element,'recall'),read(element,'depth'),read(element,'review'));
      keys.j2p.tab='window';keys.j2p.group='ELIGIBLE';closeModal();redraw();
    },
    decideCandidate:(element,sId,cId,kind,version,target)=>{
      const s=sessions.find(x=>x.id===sId);
      const c=s?.candidates.find(x=>x.id===cId);
      if(!s||!c||s.stale||s.state==='CLOSED'||!visiblePerson(c)||c.version!==version){toast('候选状态已更新，请重新核对');return;}
      if(kind==='CANCEL'&&c.latest?.id!==target||kind!=='CANCEL'&&!candidateReady(s,c))return;
      const reason=[read(element,'reason'),read(element,'details')].filter(Boolean).join(' / ').slice(0,512);
      if(!reason)return;
      closeModal();submitAction(s,c,kind,reason);
    },
    launchEvaluation, decideEvaluation, decideRelease,
    saveRelease:(element)=>{
      const id=read(element,'id'),baseline=read(element,'baseline');
      if(releaseCases.some(r=>r.id===id)){toast('发布包标识已存在');return;}
      if(!id||!baseline||!read(element,'reason'))return;
      releaseCases.unshift({id,name:read(element,'name'),state:'DRAFT',owner:'陈露',at:changedAt(),baseline});
      keys.knowledge.tab='releases';redraw();replaceDrawer(()=>releaseView(id));
    }
  };
  document.addEventListener('click',e=>{
    const button=e.target.closest('[data-wb]');
    if(!button||button.disabled)return;
    const fn=viewActions[button.dataset.wb];
    if(fn)fn(...JSON.parse(button.dataset.args||'[]'));
  });
  document.addEventListener('submit',e=>{
    const name=e.target.getAttribute('data-wb-form');
    if(!name)return;
    e.preventDefault();
    formActions[name]?.(e.target,...JSON.parse(e.target.getAttribute('data-args')||'[]'));
  });
  document.addEventListener('change',e=>{
    if(e.target.dataset.wbSelect==='people-row'){
      if(e.target.checked)selectedPeople.add(e.target.dataset.wbId);else selectedPeople.delete(e.target.dataset.wbId);
      redraw();return;
    }
    if(e.target.dataset.wbSelect==='people-page'){
      e.target.closest('table')?.querySelectorAll('[data-wb-select="people-row"]').forEach(input=>{
        if(e.target.checked)selectedPeople.add(input.dataset.wbId);else selectedPeople.delete(input.dataset.wbId);
      });
      redraw();return;
    }
    const key=e.target.dataset.wbChange;
    if(key==='selectJob'){
      keys.j2p.job=e.target.value;activeSessionId=forJob(e.target.value)[0]?.id||'';
      keys.j2p.tab='window';keys.j2p.group='ELIGIBLE';redraw();
    }
    if(key==='selectSession'){
      activeSessionId=e.target.value;keys.j2p.tab='window';keys.j2p.group='ELIGIBLE';redraw();
    }
  });
  let draggedTable='',draggedColumn='',tableResizeState=null;
  const updateTableColumnWidth = (tableId,column,width) => {
    const bounds=tableColumnBounds(tableId,column),next=Math.min(bounds.max,Math.max(bounds.min,Math.round(width)));
    const layout=tableLayout(tableId,tableWidths[tableId]?.length||0);layout.widths[column]=next;tableLayouts[tableId]=layout;
    const table=document.querySelector('.wb-table[data-wb-table="'+tableId+'"]'),col=table?.querySelector('col[data-wb-col="'+column+'"]');
    if(col)col.style.width=next+'px';
    if(table)table.style.width=((table.querySelector('.wb-check')?38:0)+layout.order.reduce((sum,index)=>sum+layout.widths[index],0))+'px';
    const resizer=table?.querySelector('.wb-column-resizer[data-wb-column="'+column+'"]');
    resizer?.setAttribute('aria-valuenow',String(next));resizer?.setAttribute('aria-valuetext',next+' 像素');
    return next;
  };
  document.addEventListener('pointerdown',e=>{
    const resizer=e.target.closest('.wb-column-resizer');if(!resizer||e.button!==0)return;
    e.preventDefault();e.stopPropagation();const tableId=resizer.dataset.wbTable,column=Number(resizer.dataset.wbColumn);
    tableResizeState={tableId,column,startX:e.clientX,startWidth:tableColumnWidth(tableId,column)};
    document.body.classList.add('is-resizing-wb-column');
  });
  window.addEventListener('pointermove',e=>{if(tableResizeState)updateTableColumnWidth(tableResizeState.tableId,tableResizeState.column,tableResizeState.startWidth+e.clientX-tableResizeState.startX);});
  window.addEventListener('pointerup',()=>{if(!tableResizeState)return;saveTableLayouts();tableResizeState=null;document.body.classList.remove('is-resizing-wb-column');toast('列宽已保存');});
  document.addEventListener('dragstart',e=>{
    const header=e.target.closest('.wb-column-head');if(!header)return;
    if(e.target.closest('.wb-column-resizer')){e.preventDefault();return;}
    draggedTable=header.dataset.wbTable;draggedColumn=header.dataset.wbColumn;header.classList.add('dragging');
    if(e.dataTransfer){e.dataTransfer.effectAllowed='move';e.dataTransfer.setData('text/plain',draggedTable+':'+draggedColumn);}
  });
  document.addEventListener('dragover',e=>{
    const header=e.target.closest('.wb-column-head');if(!header||header.dataset.wbTable!==draggedTable||header.dataset.wbColumn===draggedColumn)return;
    e.preventDefault();document.querySelectorAll('.wb-column-head.column-drop-target').forEach(x=>x.classList.remove('column-drop-target'));
    header.classList.add('column-drop-target');if(e.dataTransfer)e.dataTransfer.dropEffect='move';
  });
  document.addEventListener('drop',e=>{
    const header=e.target.closest('.wb-column-head');if(!header||header.dataset.wbTable!==draggedTable)return;
    e.preventDefault();const count=tableWidths[draggedTable]?.length||0,order=tableOrder(draggedTable,count),from=order.indexOf(Number(draggedColumn)),to=order.indexOf(Number(header.dataset.wbColumn));
    if(from>=0&&to>=0&&from!==to){order.splice(to,0,order.splice(from,1)[0]);saveTableOrder(draggedTable,order);redraw();toast('字段顺序已保存');}
  });
  document.addEventListener('dragend',()=>{draggedTable=draggedColumn='';document.querySelectorAll('.wb-column-head.dragging,.wb-column-head.column-drop-target').forEach(x=>x.classList.remove('dragging','column-drop-target'));});
  document.addEventListener('keydown',e=>{
    const resizer=e.target.closest('.wb-column-resizer');
    if(resizer&&['ArrowLeft','ArrowRight','Home'].includes(e.key)){
      e.preventDefault();e.stopPropagation();const tableId=resizer.dataset.wbTable,column=Number(resizer.dataset.wbColumn),bounds=tableColumnBounds(tableId,column);
      const next=e.key==='Home'?bounds.base:tableColumnWidth(tableId,column)+(e.key==='ArrowLeft'?-12:12);
      saveTableColumnWidth(tableId,column,updateTableColumnWidth(tableId,column,next));redraw();
      setTimeout(()=>document.querySelector('.wb-column-resizer[data-wb-table="'+tableId+'"][data-wb-column="'+column+'"]')?.focus(),0);return;
    }
    const header=e.target.closest('.wb-column-head');if(!header)return;
    if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();moveTableColumn(header.dataset.wbTable,header.dataset.wbColumn,e.key==='ArrowLeft'?-1:1);}
    if(e.key==='Home'){e.preventDefault();resetTableColumns(header.dataset.wbTable);}
  });
  return {views:{people:peoplePage,jobs:jobsPage,j2p:matchPage,knowledge:knowledgePage,evaluation:evaluationPage},person:personView};
})();
