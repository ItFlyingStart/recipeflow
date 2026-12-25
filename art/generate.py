"""Renders the pictures with a local ComfyUI (Krea 2 Turbo + BiRefNet).

Usage: python art/generate.py [name ...]     (default: all)
Writes PNGs to art/source/<kind>/. Then run art/export.py.
"""
import json
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

SERVER = "http://127.0.0.1:8188"
OUT = Path(__file__).parent / "source"

PHOTO = (
    "Editorial food photography of {}, natural soft window light from the left, appetizing "
    "realistic texture, warm neutral linen and ceramic, uncluttered composition, premium cookbook "
    "styling, shallow depth of field, the whole dish in frame, no text, no watermark, no hands"
)
ACTION = (
    "Close-up instructional food photograph of {}, ingredients and tools clearly visible, natural "
    "soft window light, neutral kitchen surface, accurate food preparation, no text, no watermark, no hands"
)
SHAPE = (
    "Product illustration of {}, soft matte 3D clay-like render, simplified rounded shapes, warm "
    "terracotta, cream and sage green colours, soft light from the top left, plain light grey "
    "background, centered, fully visible with generous margin, no text, no letters"
)

# kind: (style, width, height, cut out, {name: (subject, seed)})
KINDS = {
    # Names match the sample recipes.
    "samples": (PHOTO, 1280, 960, False, {
        "tomato-pasta": ("spaghetti with fresh tomato sauce, garlic and basil leaves in a shallow cream bowl", 11),
        "vegetable-soup": ("clear vegetable soup with diced carrots, leek rings and celeriac cubes, sprinkled with chopped parsley, in a rustic bowl", 11),
        "pancakes": ("a flat stack of large thin Dutch pancakes, as thin as crepes and as wide as the plate, golden brown spots, dark syrup drizzled on top", 11),
        "chicken-tray-bake": ("roasted golden chicken thighs with potato wedges, onion quarters and lemon slices on a baking tray, sprinkled with oregano", 11),
        "chickpea-curry": ("creamy chickpea curry with tomatoes and wilted spinach in a bowl, next to a small bowl of white rice", 11),
        "apple-crumble": ("apple crumble with a golden oat crumb topping in a ceramic oven dish, one spoonful taken out showing soft apple chunks", 11),
    }),
    # The steps of the first sample recipe.
    "steps": (ACTION, 1280, 800, False, {
        "tomato-pasta-1": ("chopped fresh tomatoes and thinly sliced garlic cloves on a wooden cutting board next to a kitchen knife", 11),
        "tomato-pasta-2": ("spaghetti cooking in a steel pot of boiling water on a stove, seen from above", 11),
        "tomato-pasta-3": ("chopped tomatoes and garlic simmering into a chunky tomato sauce in a frying pan with a wooden spoon", 11),
    }),
    "scenes": (SHAPE, 1024, 1024, True, {
        "cookbook": ("an open cookbook with blank cream pages and a wooden spoon lying next to it, a small basil sprig", 21),
        "basket": ("a woven shopping basket filled with a leek, tomatoes, a loaf of bread and a bottle of milk", 21),
        "search": ("a magnifying glass leaning against a small closed cooking pot", 21),
        "pot": ("a terracotta cooking pot with a lid on a small stove burner, with a wooden spoon beside it", 21),
    }),
    # Names match the Category enum; for recipes without a photo.
    "categories": (SHAPE, 1024, 1024, True, {
        "breakfast": ("a bowl of porridge with berries and a cup of coffee", 31),
        "lunch": ("a sandwich with cheese, lettuce and tomato on a plate", 31),
        "dinner": ("a dinner plate with a covered silver dome slightly lifted, fork and knife beside it", 31),
        "soup": ("a round soup bowl with orange soup and a spoon", 31),
        "salad": ("a wooden bowl with green salad, cherry tomatoes and cucumber slices", 31),
        "side": ("a small bowl of roasted potatoes with a rosemary sprig", 31),
        "dessert": ("a glass cup with cream pudding and a strawberry on top", 31),
        "baking": ("a round loaf of bread with a rolling pin", 31),
        "snack": ("a single golden brown soft pretzel with large salt grains, seen from the front", 31),
        "drink": ("a tall glass of lemonade with a lemon slice and a straw", 31),
    }),
}


def request(path, body=None):
    data = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request(SERVER + path, data, {"Content-Type": "application/json"})
    with urllib.request.urlopen(req) as response:
        return response.read()


def workflow(prompt, seed, width, height, cut_out):
    def node(kind, **inputs):
        return {"class_type": kind, "inputs": inputs}

    nodes = {
        "model": node("UNETLoader", unet_name="krea2\\krea2_turbo_fp8_scaled.safetensors", weight_dtype="default"),
        "clip": node("CLIPLoader", clip_name="qwen3vl_4b_fp8_scaled.safetensors", type="krea2", device="default"),
        "vae": node("VAELoader", vae_name="qwen_image_vae.safetensors"),
        "positive": node("CLIPTextEncode", clip=["clip", 0], text=prompt),
        "negative": node("ConditioningZeroOut", conditioning=["positive", 0]),
        "latent": node("EmptySD3LatentImage", width=width, height=height, batch_size=1),
        "sample": node("KSampler", model=["model", 0], positive=["positive", 0], negative=["negative", 0],
                       latent_image=["latent", 0], seed=seed, steps=8, cfg=1.0,
                       sampler_name="euler", scheduler="simple", denoise=1.0),
        "decode": node("VAEDecode", samples=["sample", 0], vae=["vae", 0]),
        "save": node("PreviewImage", images=["decode", 0]),
    }
    if cut_out:
        # This node fails unless every "optional" input is present.
        nodes["cutout"] = node(
            "BiRefNetRMBG", image=["decode", 0], model="BiRefNet-general", sensitivity=1.0,
            mask_blur=0, mask_offset=0, invert_output=False, refine_foreground=True,
            unload_model=False, background="Alpha", background_color="#222222")
        nodes["save"]["inputs"]["images"] = ["cutout", 0]
    return nodes


def main():
    wanted = set(sys.argv[1:])
    jobs = {}
    for kind, (style, width, height, cut_out, pictures) in KINDS.items():
        (OUT / kind).mkdir(parents=True, exist_ok=True)
        for name, (subject, seed) in pictures.items():
            if wanted and name not in wanted:
                continue
            body = {"prompt": workflow(style.format(subject), seed, width, height, cut_out)}
            jobs[json.loads(request("/prompt", body))["prompt_id"]] = OUT / kind / f"{name}.png"
    failed = []
    while jobs:
        time.sleep(0.5)
        for job, target in list(jobs.items()):
            result = json.loads(request("/history/" + job)).get(job)
            if result is None:
                continue
            del jobs[job]
            if result["status"]["status_str"] != "success":
                failed.append(target.stem)
                continue
            image = result["outputs"]["save"]["images"][0]
            target.write_bytes(request("/view?" + urllib.parse.urlencode(image)))
            print(target.stem, "ok", flush=True)
    if failed:
        sys.exit("Failed: " + ", ".join(failed))


if __name__ == "__main__":
    main()
