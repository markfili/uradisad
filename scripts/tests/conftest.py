import shutil
from pathlib import Path

import pytest
from PIL import Image

FIXTURES = Path(__file__).parent / "fixtures"


@pytest.fixture
def root(tmp_path):
    """A copy of the fixture repo (data/ + assets/) in a temp dir."""
    shutil.copytree(FIXTURES / "data", tmp_path / "data")
    shots = tmp_path / "assets" / "screenshots"
    shots.mkdir(parents=True)
    Image.new("RGB", (1280, 800), "red").save(shots / "aaaa.jpg")
    (tmp_path / "assets" / "icon").mkdir()
    Image.new("RGBA", (512, 512), (43, 75, 238, 0)).save(tmp_path / "assets" / "icon" / "icon.png")
    (tmp_path / "assets" / "fonts").mkdir()
    (tmp_path / "data" / "events" / "img").mkdir()
    return tmp_path


@pytest.fixture
def catalog(root):
    from catalog.load import load
    return load(root / "data", root / "assets")
