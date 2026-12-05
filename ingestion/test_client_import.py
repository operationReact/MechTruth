import json, unittest
from client_import import validate

def fixture():
    return ["FIX-1","Synthetic","Alpha","Series 1",2015,"Active","=1","Hatchback","A","Petrol","5MT","1000 cc","50 bhp","BS-IV","Active"]

class Validation(unittest.TestCase):
    def test_valid(self):
        row=fixture()
        self.assertEqual(validate(json.dumps([row]).encode())[0][-1],row)
    def test_duplicate(self):
        with self.assertRaises(ValueError):validate(json.dumps([fixture(),fixture()]).encode())
    def test_invalid_end(self):
        row=fixture();row[5]=2012;row[14]="Discontinued"
        with self.assertRaises(ValueError):validate(json.dumps([row]).encode())
    def test_no_formula(self):
        row=fixture();row[6]=12
        with self.assertRaises(ValueError):validate(json.dumps([row]).encode())
if __name__=="__main__":unittest.main()
