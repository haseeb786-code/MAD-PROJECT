"""Capture genuine screens and verify the standalone app via its Android accessibility tree."""
import re
import subprocess
import time
import xml.etree.ElementTree as ET
from pathlib import Path

PACKAGE = "edu.cust.asd_care_companion"
OUT = Path("screenshots")
OUT.mkdir(exist_ok=True)

def adb(*args):
    return subprocess.check_output(["adb", *args], stderr=subprocess.STDOUT)

def shell(*args):
    return adb("shell", *args).decode(errors="replace")

def dump():
    shell("rm", "-f", "/sdcard/care-ui.xml")
    shell("uiautomator", "dump", "/sdcard/care-ui.xml")
    return shell("cat", "/sdcard/care-ui.xml")

def locate(text, seconds=30, exact=False):
    deadline=time.monotonic()+seconds
    last=""
    while time.monotonic()<deadline:
        try:
            last=dump()
            nodes=ET.fromstring(last).iter("node")
            candidates=[]
            for n in nodes:
                attrs=n.attrib
                label=attrs.get("text","")+" "+attrs.get("content-desc","")
                if (attrs.get('class')=='android.widget.EditText' if text=='@edit' else (text.lower()==label.strip().lower().split('\n')[0] if exact else text.lower() in label.lower())):
                    bounds=re.findall(r"\d+",attrs.get("bounds",""))
                    if len(bounds)==4:
                        x1,y1,x2,y2=map(int,bounds)
                        if x2>x1 and y2>y1:
                            candidates.append(((x2-x1)*(y2-y1),(x1+x2)//2,(y1+y2)//2))
            if candidates:
                _,x,y=min(candidates)
                return x,y,last
        except (subprocess.CalledProcessError, ET.ParseError):
            pass
        time.sleep(2)
    (OUT/"last-ui.xml").write_text(last)
    raise RuntimeError("Visible UI label not found: "+text)

def tap(text, seconds=30):
    x,y,_=locate(text,seconds)
    shell("input","tap",str(x),str(y))
    time.sleep(1)

def capture(name, expected):
    _,_,xml=locate(expected)
    (OUT/(name+".xml")).write_text(xml)
    (OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
    print("VERIFIED_SCREEN",name,expected,flush=True)

def swipe_up():
    shell("input","swipe","160","500","160","220","450")
    time.sleep(1)

# Disposable CI emulator only. Use a tall phone viewport for the report.
shell("wm","size","1080x1920")
shell("wm","density","300")
shell("settings","put","secure","show_ime_with_hard_keyboard","0")
def start():
    shell("am","start","-W","-n",PACKAGE+"/.MainActivity")
def enter(value):
    tap('@edit')
    shell('input','text',value.replace(' ','%s'))
    time.sleep(1)
    if 'mInputShown=true' in shell('dumpsys','input_method'):
        shell('input','keyevent','4')
        time.sleep(1)
def click(label):
    for _ in range(3):
        try:
            x,y,_=locate(label,5,exact=True)
            shell('input','tap',str(x),str(y))
            time.sleep(1.1)
            return
        except RuntimeError:
            shell('input','swipe','480','1320','480','440','400')
    tap(label)
def login(role):
    pw={'Parent':'Home4826','Therapist':'Play6194','Caretaker':'Care5732','Physician':'View8275'}[role]
    tap(role)
    enter(pw)
    click('Sign in')
    locate('Team practice',60)
def switch(role):
    click('Switch profile')
    login(role)
    tap('Team practice')

shell("pm","clear",PACKAGE)
start()
capture("01-login","Welcome back")
enter('Incorrect')
click('Sign in')
capture("02-rejected","Incorrect password")
login('Parent')
click('Load sample records')
time.sleep(1)
shell('input','swipe','480','430','480','1310','400')
time.sleep(1)
capture('03-dashboard','1 of 3 complete')
click('Plan')
capture('04-plan','Daily plan')
tap('New activity')
capture('05-editor','New activity')
shell('input','keyevent','4')
click('Journal')
capture('06-journal','Behavior journal')
click('Progress')
capture('07-progress','Weekly progress')
shell("am","force-stop",PACKAGE)
start()
locate("Welcome back")
login('Parent')
capture('08-reopened','1 of 3 complete')
tap('Team practice')
enter('Take turns with a ball')
capture('09-goal','Independent target')
click('Send to therapist')
switch('Therapist')
enter('Roll the ball back and forth')
capture('10-design','Total attempts')
click('Assign to caretaker')
switch('Caretaker')
click('Start timer')
click('Independent')
click('Supported')
capture('11-live','2 of 4 attempts')
click('Independent')
click('Independent')
enter('Waited calmly between turns')
click('Send for review')
switch('Physician')
enter('Please bring the activity summary next time')
capture('12-review','75% independent')
click('Send feedback')
switch('Parent')
capture('13-response','Acknowledge and finish')
click('Acknowledge and finish')
capture('14-history','75% independent across')

def open_case(role):
    shell('am','force-stop',PACKAGE)
    start()
    locate('Welcome back')
    login(role)
    tap('Case review')

open_case('Parent')
tap('Allow review')
enter('Shared a ball during home practice')
capture('15-intake','Submit intake')
click('Submit intake')
locate('Therapist assessment')
open_case('Therapist')
enter('Three independent turns and one supported turn')
capture('16-assessment','Submit assessment')
click('Submit assessment')
locate('Physician review')
open_case('Physician')
enter('Bring the session summary to the follow up')
capture('17-release','Release to family')
click('Release to family')
locate('Family response')
open_case('Parent')
click('Confirm follow-up')
capture('18-confirm','Follow-up confirmed')
print('STANDALONE_UI_VERIFICATION_COMPLETE',flush=True)
