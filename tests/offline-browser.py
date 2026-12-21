"""Run from repository root with Python Playwright and Chromium installed.
Uses an isolated browser and mocked Supabase API, never modifies production data."""
import json, os, threading, time
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from playwright.sync_api import sync_playwright

class Quiet(SimpleHTTPRequestHandler):
    def log_message(self,*args): pass
server=ThreadingHTTPServer(('127.0.0.1',0),Quiet)
threading.Thread(target=server.serve_forever,daemon=True).start()
url=f'http://127.0.0.1:{server.server_port}/'
KEY='sharpe-family-quiz-v1'
token='a'*64
memkey=KEY+'-seen-'+token[:16]
requests=[]
seen={}
score_ids=set()
fail={'question_mark':True}

def api(route):
    req=route.request
    if req.method=='OPTIONS':
        route.fulfill(status=204,headers={'access-control-allow-origin':'*','access-control-allow-headers':'content-type','access-control-allow-methods':'POST, OPTIONS'})
        return
    body=req.post_data_json
    action=body['action'];requests.append(body)
    if action=='question_mark':
        seen[body['id']]=int(time.time()*1000000)
        if fail['question_mark']:
            fail['question_mark']=False
            route.abort()
            return
        result={'ok':True}
    elif action=='questions_seen':
        result={'seen':list(seen),'dates':seen,'cycles':{},'recent':list(seen)[-6:]}
    elif action=='profile_record':
        score_ids.add(body['gameId']);result={'ok':True}
    elif action=='create_lobby':
        result={'open':True,'round':1,'generation':1,'side':0,'host':True,'names':[],'players':{},'scores':{},'limit':body['limit'],'code':body['code'],'invite':body['invite']}
    elif action=='read':
        original=next((r for r in requests if r['action']=='create_lobby'),None)
        result={'open':True,'round':1,'generation':1,'side':0,'host':True,'names':[],'players':{},'scores':{},'limit':2,'code':body['code'],'invite':original['invite'] if original else '{}'}
    else:
        result={'ok':True}
    route.fulfill(status=200,headers={'access-control-allow-origin':'*'},json=result)

def start(page,coop=False):
    page.locator('#qCoop' if coop else '#qSolo').click()
    page.locator('#qLength').fill('2')
    page.locator('#qPrepare').click()
    if coop: page.locator('#qStart').click()
    page.locator('#qSkip').wait_for()

def state(page):
    return page.evaluate(f'JSON.parse(localStorage.getItem("{KEY}"))')

def finish(page):
    page.locator('#qSkip').click();page.locator('#qNext').click()
    page.locator('#qSkip').click();page.locator('#qNext').click()
    page.locator('#qMenu').wait_for()

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ.get('CHROMIUM'),args=['--no-sandbox'])
    context=browser.new_context()
    context.route('https://*.supabase.co/**',api)
    page=context.new_page()
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(url)
    page.get_by_text('Solo & local multiplayer ready offline',exact=False).wait_for(timeout=20000)
    # Use existing profile, keep local-only memory distinct from cloud state.
    page.evaluate('(v)=>localStorage.setItem("family-profile-v1",JSON.stringify(v))',{'name':'Offline tester','token':token,'avatar':'🙂'})
    context.set_offline(True)
    page.reload()
    page.get_by_text('Offline · Solo & local multiplayer ready offline',exact=False).wait_for()
    page.locator('#quizMode').click()
    start(page)
    first=state(page)['route']
    page.reload()
    assert state(page)['route']==first
    finish(page)
    assert page.locator('body').inner_text().find('points')>=0
    page.locator('#qMenu').click()
    start(page,True)
    second=state(page)['route']
    assert not {x['id'] for x in first}&{x['id'] for x in second}
    finish(page)
    assert len(page.evaluate(f'JSON.parse(localStorage.getItem("{KEY}-history"))'))==2
    memory=page.evaluate('(key)=>JSON.parse(localStorage.getItem(key))',memkey)
    assert len(memory['pending'])==4 and len(memory['seen'])==4, memory
    assert len(page.evaluate('JSON.parse(localStorage.getItem("family-profile-pending"))'))==2
    assert not requests,requests
    # Offline navigation loads other cached shells without contacting API.
    page.goto(url+'speed.html?mode=gamble')
    page.get_by_role('heading',name='🪙 Quiz Gamble').wait_for()
    page.goto(url+'?menu=1')
    page.locator('#quizMode').wait_for()
    # Retry while on home, not just quiz page. First mark intentionally loses
    # response after server accepts it; stable event should be resent.
    context.set_offline(False)
    page.wait_for_function('(key)=>JSON.parse(localStorage.getItem(key)).pending.length===0',arg=memkey,timeout=30000)
    page.wait_for_function('JSON.parse(localStorage.getItem("family-profile-pending")).length===0',timeout=30000)
    marks=[r for r in requests if r['action']=='question_mark']
    assert len(marks)==5 and marks[0]['event']==marks[1]['event'],marks
    assert len(score_ids)==2
    assert len(seen)==4
    page.locator('#quizMode').click()
    page.locator('#qMenu').click()
    start(page)
    assert not {x['id'] for x in state(page)['route']}&set(seen)-{state(page)['route'][0]['id']}
    finish(page)
    page.locator('#qMenu').click()
    # Online flow is separate from local play: create an online waiting room.
    page.locator('#qIndividual').click();page.locator('#qLength').fill('2');page.locator('#qPrepare').click()
    page.get_by_role('heading',name='Waiting room').wait_for(timeout=15000)
    assert any(r['action']=='create_lobby' for r in requests)
    assert not errors,errors
    context.close()
    browser.close()
server.shutdown()
print('PASS: offline cache, solo & cooperative rounds, reload, scores, no repeated questions, queued replay, online lobby (mock).')
