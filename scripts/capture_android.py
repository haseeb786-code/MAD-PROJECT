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
                if (attrs.get('class')=='android.widget.EditText' if text=='@edit' else (text.lower()==label.strip().lower() if exact else text.lower() in label.lower())):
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

# Test the actual compiled APK, not an integration-test entrypoint.
shell("pm","clear",PACKAGE)
shell("am","start","-W","-n",PACKAGE+"/.MainActivity")
capture("01-onboarding","Choose a profile")
tap("Parent")
capture("07-standalone-launch","Hello, Amina")
try:
    tap("Load sample records",8)
except RuntimeError:
    swipe_up()
    tap("Load sample records")
time.sleep(2)
shell("input","swipe","160","200","160","500","450")
time.sleep(1)
capture("06-dashboard","Today’s progress")
tap("Plan")
capture("03-daily-plan","Daily plan")
tap("New activity")
capture("02-activity-editor","New activity")
shell("input","keyevent","4")
tap("Journal")
capture("04-journal","Behavior journal")
tap("Progress")
capture("05-progress","Weekly progress")
shell("am","force-stop",PACKAGE)
shell("am","start","-W","-n",PACKAGE+"/.MainActivity")
capture("08-persisted-dashboard","Hello, Amina")
for number,role,name in [('09','Caretaker','Bilal'),('10','Physician','Dr. Noor'),('11','Therapist','Sara')]:
    # Android exposes both toolbar buttons without Flutter tooltip text.
    toolbar = []
    for node in ET.fromstring(dump()).iter('node'):
        if node.get('class') == 'android.widget.Button':
            left, top, right, bottom = map(int, re.findall(r"\d+",node.get('bounds')))
            toolbar.append((top,left,(left+right)//2,(top+bottom)//2))
    first, second = sorted(toolbar)[:2]
    assert first[0] == second[0] and first[1] < second[1], toolbar
    shell('input','tap',str(first[2]),str(first[3]))
    locate('Choose a profile')
    try:
        tap(role,6)
    except RuntimeError:
        swipe_up()
        tap(role)
    capture(number+"-"+role.lower(),"Hello, "+name)
print("STANDALONE_UI_VERIFICATION_COMPLETE" ,flush=True)
