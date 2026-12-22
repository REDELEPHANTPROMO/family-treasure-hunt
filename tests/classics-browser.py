"""Mobile viewport smoke test of all eight local games, including offline resume."""
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
import threading
from playwright.sync_api import sync_playwright
class Quiet(SimpleHTTPRequestHandler):
    def log_message(self,*args): pass
server=ThreadingHTTPServer(('127.0.0.1',0),Quiet)
threading.Thread(target=server.serve_forever,daemon=True).start()
url=f'http://127.0.0.1:{server.server_port}/'
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
    c=browser.new_context(viewport={'width':390,'height':844},is_mobile=True,has_touch=True,device_scale_factor=2)
    page=c.new_page()
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(url+'?menu=1')
    page.get_by_role('link',name='Play Chess',exact=True).wait_for()
    page.evaluate('navigator.serviceWorker.ready')
    page.wait_for_function('!!navigator.serviceWorker.controller')
    for game in ['four','three','squares','draughts','chess','hangman','mystery','identity']:
        page.goto(url+'classic.html?game='+game)
        page.get_by_role('button',name='Start new match').click()
        assert page.locator('.classic-score').count()==1,game
        if game=='four':
            for col in [1,2,1,2,1,2,1]:
                page.get_by_role('button',name=f'Column {col}, row 1 empty').click()
            page.get_by_text('Player 1 wins!',exact=True).wait_for()
        elif game=='three':
            for i in [1,4,2,5,3]:
                page.get_by_role('button',name=f'Square {i} empty').click()
            page.get_by_text('Player 1 wins!',exact=True).wait_for()
        elif game=='squares':
            page.get_by_role('button',name='Horizontal line 1',exact=True).click()
            page.get_by_role('button',name='Vertical line 1',exact=True).click()
        elif game=='draughts':
            page.get_by_role('button',name='a3 white disc').click()
            page.get_by_role('button',name='b4 empty').click()
        elif game=='chess':
            page.get_by_role('button',name='e2 white pawn').click()
            page.get_by_role('button',name='e4 empty').click()
            assert page.get_by_role('button',name='e4 white pawn').count()
        elif game=='hangman':
            page.get_by_role('button',name='A',exact=True).click()
            assert page.get_by_role('button',name='A',exact=True).is_disabled()
        elif game=='mystery':
            page.get_by_role('button',name='Select Alex',exact=True).click()
            page.get_by_role('button',name='Player 2 — ready',exact=True).click()
            page.get_by_role('button',name='Select Sam',exact=True).click()
            page.get_by_role('button',name='Player 1 — ready',exact=True).click()
            page.get_by_role('button',name='Ask question').click()
            page.get_by_role('button',name='Player 2 — ready',exact=True).click()
            page.once('dialog',lambda d:d.accept())
            page.get_by_role('button',name='Select Alex',exact=True).click()
            page.get_by_text('Player 2 wins!',exact=True).wait_for()
        else:
            page.get_by_role('button',name='Start guessing').click()
            page.get_by_role('button',name='✓ Correct').click()
            page.get_by_role('button',name='End turn').click()
            page.get_by_role('button',name='Start guessing').click()
            page.get_by_role('button',name='↻ Pass').click()
            page.get_by_role('button',name='End turn').click()
            page.get_by_text('Player 1 wins!',exact=True).wait_for()
        assert page.evaluate('document.documentElement.scrollWidth <= innerWidth+1'),game
        print('PASS mobile',game,flush=True)
    c.set_offline(True)
    page.goto(url+'classic.html?game=chess')
    page.get_by_role('button',name='Resume saved game').click()
    assert page.get_by_role('button',name='e4 white pawn').count()
    page.get_by_role('button',name='e7 black pawn').click()
    page.get_by_role('button',name='e5 empty').click()
    assert page.get_by_role('button',name='e5 black pawn').count()
    assert not errors,errors
    print('PASS offline resume and further legal moves')
    browser.close()
