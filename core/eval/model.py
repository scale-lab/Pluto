# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
import os
import re
import sys
import argparse
from typing import List

import torch
import openai
import anthropic
from anthropic import Anthropic
from transformers import pipeline
from transformers import AutoTokenizer, AutoModelForCausalLM, BitsAndBytesConfig
from openai import OpenAI
from peft import PeftModel, PeftConfig

from core.utils import get_logger
from core.eval.prompt import SYS_PROMPT_P1, USER_INSTRUCTION_P1

os.environ["TOKENIZERS_PARALLELISM"] = "false"


class AnthropicModel:
    model_ids = {
       "haiku": "claude-haiku-4-5-20251001",
        "claude-haiku-4-5": "claude-haiku-4-5-20251001",
        "sonnet": "claude-sonnet-4-5-20250929",
        "claude-sonnet-4-5": "claude-sonnet-4-5-20250929",
        "claude-3.7-sonnet": "claude-3-7-sonnet-20250219",
    }

    def __init__(self, name: str):
        self.tokenizer = None
        api_key = os.environ.get("ANTHROPIC_API_KEY")
        self.client = Anthropic(api_key=api_key)
        self.name = self.model_ids[name]

    def generate_chat_template(self, system_prompt, user_prompt: str, assistant_answer: str = "", tokenizer=None):
        messages = []

        if assistant_answer:
            messages.append({
                "role": "assistant",
                "content": assistant_answer
            })

        messages.append({
            "role": "user",
            "content": system_prompt + user_prompt
        })
        return messages

    def _extract_text(self, response):
        parts = []
        for block in response.content:
            if getattr(block, "type", None) == "text":
                parts.append(block.text)
        return "".join(parts)

    def message(self, system_prompt, user_prompt, temperature=0.4, num_samples=1):
        answers = []

        for _ in range(num_samples):
            try:
                response = self.client.messages.create(
                    model=self.name,
                    system="",
                    messages=self.generate_chat_template(system_prompt, user_prompt, assistant_answer=""),
                    max_tokens=4096,
                    temperature=temperature,
                )
                answers.append(self._extract_text(response))
            except anthropic.APIError as e:
                print(f"Anthropic APIError: {e}.", flush=True)
                sys.exit(0)

        return answers

    def message_batch(self, prompts, temperature=0.4, num_samples=1):
        all_answers = []

        print(prompts)
        print(prompts[0])
        for user_prompt in prompts[0]["content"]:
            print(user_prompt)
            try:
                answers = []
                for _ in range(num_samples):
                    response = self.client.messages.create(
                        model=self.name,
                        system="",
                        messages=self.generate_chat_template("", user_prompt, assistant_answer=""),
                        max_tokens=4096,
                        temperature=temperature,
                    )
                    answers.append(self._extract_text(response))
                all_answers.extend(answers)
            except anthropic.APIError as e:
                print(f"Anthropic APIError for prompt {user_prompt[:80]}...: {e}.", flush=True)
                all_answers.append([None] * num_samples)

        return all_answers

class GPTModel:
    names = [
        'gpt-3.5-turbo',
        'gpt-3.5-turbo-0125',
        'gpt-4-turbo-2024-04-09',
        'gpt-4o-2024-05-13',
        'gpt-4o-mini-2024-07-18',
        'gpt-4o-mini',
        'gpt-4-turbo'
    ]

    def __init__(self, name):
        self.name = name
        self.tokenizer = None
        api_key = os.environ.get('OPENAI_KEY')
        self.client = OpenAI(api_key=api_key)

    def generate_chat_template(self, system_prompt: str, user_prompt: str, assistant_answer: str = "", tokenizer=None):
        messages = []

        if system_prompt:
            messages.append({
                'role': 'system',
                'content': system_prompt
            })

        if assistant_answer:
            messages.append({
                'role': 'assistant',
                'content': assistant_answer
            })

        messages.append({
            'role': 'user',
            'content': user_prompt
        })

        return messages

    def message(self, system_prompt, user_prompt, temperature=0.4, num_samples=1):
        answers = []
        prompt = self.generate_chat_template(
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        try:
            response = self.client.chat.completions.create(
                model=self.name,
                messages=prompt,
                temperature=temperature,
                n=num_samples,
                seed=0
            )

            for choice in response.choices:
                answers.append(choice.message.content)
            return answers
        except openai.OpenAIError as e:
            print(f"OpenAIError: {e}.", flush=True)
            sys.exit(0)

    def fix_prompt_format(self, sys_prompt, user_prompt):
        fixed = []
        fixed.append({
            "role": 'system',
            "content": sys_prompt
        })
        fixed.append({
            "role": 'user',
            "content": user_prompt
        })
        return fixed

    def message_batch(self, prompts, temperature=0.4, num_samples=1):
        all_answers = []
        for sys_prompt, user_prompt in zip(prompts[0]['content'], prompts[1]['content']):
            try:
                prompt = self.fix_prompt_format(
                    sys_prompt,
                    user_prompt
                )
                response = self.client.chat.completions.create(
                    model=self.name,
                    messages=prompt,
                    temperature=temperature,
                    n=num_samples,
                    seed=0
                )
                answers = [choice.message.content for choice in response.choices]
                all_answers.extend(answers)
            except openai.OpenAIError as e:
                print(f"OpenAIError for prompt {prompt}: {e}.", flush=True)
                all_answers.append([None] * num_samples)
        return all_answers


class DeepSeekModel():

    model_ids = {
        "deepseek-r1": "deepseek-reasoner",
        "deepseek-v3": "deepseek-chat"
    }

    def __init__(self, name):
        super().__init__()
        self.tokenizer = None
        api_key = os.environ.get("DEEPSEEK_API_KEY")
        self.client = OpenAI(api_key=api_key, base_url="https://api.deepseek.com")
        self.name = DeepSeekModel.model_ids[name]

    def generate_chat_template(self, system_prompt: str, user_prompt: str, tokenizer=None):
        messages = []
        if system_prompt:
            messages = [{
                'role': 'system',
                'content': system_prompt
            }]

        messages.append({'role': 'user', 'content': user_prompt})

        return messages

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        answers = []
        prompt = self.generate_chat_template(
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        response = self.client.chat.completions.create(
            model=self.name,
            messages=prompt,
            temperature=temperature,
            n=num_samples,
        )

        for choice in response.choices:
            answers.append(choice.message.content)
        return answers

    def fix_prompt_format(self, sys_prompt, user_prompt):
        fixed = []
        fixed.append({
            "role": 'system',
            "content": sys_prompt
        })
        fixed.append({
            "role": 'user',
            "content": user_prompt
        })
        return fixed

    def message_batch(self, prompts, temperature=0.4, num_samples=1):
        all_answers = []
        for sys_prompt, user_prompt in zip(prompts[0]['content'], prompts[1]['content']):
            try:
                prompt = self.fix_prompt_format(
                    sys_prompt,
                    user_prompt
                )
                answers = []
                for _ in range(num_samples):
                    response = self.client.chat.completions.create(
                        model=self.name,
                        messages=prompt,
                        temperature=temperature,
                        seed=0
                    )
                    answers.append(response.choices[0].message.content)
                all_answers.extend(answers)
            except openai.OpenAIError as e:
                print(f"OpenAIError for prompt {prompt}: {e}.", flush=True)
                all_answers.append([None] * num_samples)
        
        return all_answers



class HFModel:

    model_instruct_ids = {
        "mistral": "mistralai/Mistral-7B-Instruct-v0.1",
        "mixtral": "mistralai/Mixtral-8x7B-Instruct-v0.1",
        "llama3:8b": "meta-llama/Meta-Llama-3-8B-Instruct",
        "llama3:70b": "meta-llama/Meta-Llama-3-70B-Instruct",
        "llama3.1": "meta-llama/Meta-Llama-3.1-8B-Instruct",
        "llama3.1:70b": "meta-llama/Llama-3.1-70B-Instruct",
        "llama3.1:8b": "meta-llama/Meta-Llama-3.1-8B-Instruct",
        "llama3.3:70b": "meta-llama/Llama-3.3-70B-Instruct",
        "codellama:70b": "meta-llama/CodeLlama-70b-Instruct-hf",
        "qwen2.5-coder:7b": "Qwen/Qwen2.5-Coder-7B-Instruct",
        "codegen-16b-verilog": "shailja/fine-tuned-codegen-16B-Verilog",
        "codegen-6b-verilog": "shailja/fine-tuned-codegen-6B-Verilog",
        "rtlcoder-deepseek": "ishorn5/RTLCoder-Deepseek-v1.1",
        "rtlcoder-mistral": "ishorn5/RTLCoder-v1.1",
    }

    def __init__(self):
        self.access_token = os.environ.get('HF_ACCESS_TOKEN')
        self.cache_dir = os.environ.get('HF_CACHE_DIR')

    def load(self, model_id, add_special_tokens=True, lora_path=None, merge_lora=False, device_map='cuda'):
        compute_dtype = getattr(torch, "float16")
        bnb_config = BitsAndBytesConfig(
            load_in_4bit=True,
            bnb_4bit_quant_type='nf4',
            bnb_4bit_compute_dtype=compute_dtype,
            bnb_4bit_use_double_quant=True,
        )

        base_model = AutoModelForCausalLM.from_pretrained(
            model_id,
            device_map=device_map, 
            token=self.access_token,
            quantization_config=bnb_config,
            cache_dir=self.cache_dir
        )

        if lora_path is None:
            model = base_model
        else:
            model = PeftModel.from_pretrained(base_model, lora_path, device_map=device_map)

            if merge_lora:
                model = model.merge_and_unload() 

        tokenizer = AutoTokenizer.from_pretrained(
            model_id,
            token=self.access_token,
            cache_dir=self.cache_dir,
        )
        if add_special_tokens:
            tokenizer.pad_token = tokenizer.eos_token
            tokenizer.padding_side = "right"

        return model, tokenizer

    def apply_chat_template(self, tokenizer, messages, add_generation_prompt=False):
        padding_side_default = tokenizer.padding_side
        tokenizer.padding_side = "left"

        encodeds = tokenizer.apply_chat_template(
            messages,
            tokenize=False,
            add_generation_prompt=add_generation_prompt
        )

        tokenizer.padding_side = padding_side_default
        return encodeds

    def call(self, prompt: List[dict], max_tokens: int = 1024, top_k: int = 50, top_p: int = 1, temperature: float = 0.1, terminators=None, num_return_sequences: bool = 1):

        input_ids = self.tokenizer(
            prompt,
            padding='longest',
            add_special_tokens=True,
            return_tensors="pt"
        ).to(self.model.device)

        model_to_use = self.model

        if terminators:
            outputs = model_to_use.generate(
                **input_ids,
                max_new_tokens=max_tokens,
                do_sample=True,
                top_k=top_k,
                top_p=top_p,
                temperature=temperature,
                eos_tok_id=terminators,
                num_return_sequences=num_return_sequences
            )
        else:
            outputs = model_to_use.generate(
                **input_ids,
                max_new_tokens=max_tokens,
                do_sample=True,
                top_k=top_k,
                top_p=top_p,
                temperature=temperature,
                num_return_sequences=num_return_sequences
            )

        answer = self.tokenizer.batch_decode(
            sequences=outputs,
            skip_special_tokens=True,
            clean_up_tokenization_spaces=True
        )
        return answer


class LlamaModel(HFModel):

    model_ids = {
        "llama3.1:8b": "meta-llama/Meta-Llama-3.1-8B-Instruct",
        "llama3:8b": "meta-llama/Meta-Llama-3-8B-Instruct",
        "llama3.1:70b": "meta-llama/Llama-3.1-70B-Instruct",
        "llama3.3:70b": "meta-llama/Llama-3.3-70B-Instruct"
    }

    def __init__(self, name, load_model=True):
        super().__init__()

        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=LlamaModel.model_ids[name],
                add_special_tokens=True
            )

    def _parse_answer(self, answer):
        pattern = r'(?:.*assistant)([\s\S]*)'
        match = re.findall(pattern, answer, re.DOTALL)
        if match:
            result = match[-1]
        else:
            result = None
        return result

    def generate_chat_template(self, tokenizer, system_prompt: str, user_prompt: str, assistant_answer: str = "") -> List[dict]:
        messages = []
        if system_prompt:
            messages = [{"role": "assistant", "content": system_prompt}]

        messages.append({"role": "user", "content": user_prompt})

        if assistant_answer:
            messages.append({"role": "assistant", "content": assistant_answer})

        llama_template = self.apply_chat_template(
            messages=messages,
            add_generation_prompt=False,
            tokenizer=tokenizer
        )

        return llama_template

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):

        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt,
        )

        # TODO: FIX ME
        prompt = [prompt]
        answers = self.call(
            prompt=prompt,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        batch_size = len(prompt)
        batch_responses = []

        for i in range(0, num_samples * batch_size, num_samples):
            response_parsed = [self._parse_answer(answer) for answer in answers[i:i + num_samples]]
            batch_responses.append(response_parsed)

        return batch_responses[0]  # TODO: FIX ME

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        batch_size = len(prompts)
        batch_responses = []

        for i in range(0, num_samples * batch_size, num_samples):
            response_parsed = [self._parse_answer(answer) for answer in answers[i:i + num_samples]]
            batch_responses.append(response_parsed if num_samples > 1 else response_parsed[0])

        flat_responses = []
        for responses in batch_responses:
            if isinstance(responses, list):
                flat_responses.extend(responses)
            else:
                flat_responses.append(responses)

        return flat_responses  # always a flat list of strings


class CodeLlamaModel(HFModel):
    model_ids = {
        "codellama:70b": "codellama/CodeLlama-70b-Instruct-hf",
        "codellama:34b": "codellama/CodeLlama-34b-Instruct-hf"
    }

    def __init__(self, name, load_model=True):
        super().__init__()
        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=CodeLlamaModel.model_ids[name],
                add_special_tokens=True
            )

    def _parse_answer(self, answer):
        pattern = r'(?:.*assistant)([\s\S]*)'
        match = re.findall(pattern, answer, re.DOTALL)
        return match[-1] if match else None

    def generate_chat_template(self, tokenizer, system_prompt: str, user_prompt: str, assistant_answer: str = ""):
        messages = []

        if system_prompt:
            messages.append({"role": "system", "content": system_prompt})

        messages.append({"role": "user", "content": user_prompt})

        if assistant_answer:
            messages.append({"role": "assistant", "content": assistant_answer})

        return self.apply_chat_template(
            messages=messages,
            add_generation_prompt=False,
            tokenizer=tokenizer
        )

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt,
        )
        prompt = [prompt]
        answers = self.call(
            prompt=prompt,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        response_parsed = [self._parse_answer(ans) for ans in answers[:num_samples]]
        return response_parsed if num_samples > 1 else response_parsed[0]

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        batch_size = len(prompts)
        batch_responses = []
        for i in range(0, num_samples * batch_size, num_samples):
            parsed = [self._parse_answer(ans) for ans in answers[i:i + num_samples]]
            batch_responses.append(parsed if num_samples > 1 else parsed[0])

        flat_responses = []
        for response in batch_responses:
            if isinstance(response, list):
                flat_responses.extend(response)
            else:
                flat_responses.append(response)

        return flat_responses


class DeepSeekCoderModel(HFModel):
    model_ids = {
        "deepseek-coder-33b": "deepseek-ai/deepseek-coder-33b-instruct"
    }

    def __init__(self, name, load_model=True):
        super().__init__()
        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=self.model_ids[name],
                add_special_tokens=True
            )

    def generate_chat_template(self, tokenizer, system_prompt: str, user_prompt: str, assistant_answer: str = ""):
        # This is not a chat model — treat everything as a single flat prompt string
        return (system_prompt + "\n" + user_prompt).strip()

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        prompt = [prompt]  # Wrap for batching
        answers = self.call(
            prompt=prompt,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        parsed = [ans for ans in answers[:num_samples]]
        return parsed if num_samples > 1 else parsed[0]

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        batch_size = len(prompts)
        batch_responses = []
        for i in range(0, num_samples * batch_size, num_samples):
            parsed = [ans for ans in answers[i:i + num_samples]]
            batch_responses.append(parsed if num_samples > 1 else parsed[0])

        flat_responses = []
        for responses in batch_responses:
            if isinstance(responses, list):
                flat_responses.extend(responses)
            else:
                flat_responses.append(responses)

        return flat_responses


class MistralModel(HFModel):
    model_ids = {
        "mistral": "mistralai/Mistral-7B-Instruct-v0.3",
        "mixtral": "mistralai/Mixtral-8x7B-Instruct-v0.1",
    }

    def __init__(self, name, load_model=True):
        super().__init__()

        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=MistralModel.model_ids[name],
                add_special_tokens=True
            )

    def generate_chat_template(self, tokenizer, system_prompt: str, user_prompt: str, assistant_answer: str = "") -> List[dict]:
        combined_prompt = user_prompt
        if system_prompt:
            combined_prompt = system_prompt + '\n\n' + user_prompt

        messages = [{
            'role': 'user',
            'content': combined_prompt
        }]

        messages.append({"role": "assistant", "content": assistant_answer})

        mistral_template = self.apply_chat_template(
            messages=messages,
            add_generation_prompt=False,
            tokenizer=tokenizer
        )

        return mistral_template

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        answers = self.call(
            prompt=prompt,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        batch_size = len(prompt)
        batch_responses = []
        for i in range(0, num_samples * batch_size, num_samples):
            response_parsed = [answer for answer in answers[i:i + num_samples]]
            batch_responses.append(response_parsed)

        return batch_responses

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        return [answer for answer in answers]

class QwenModel(HFModel):
    model_ids = {
        "qwen2.5-coder": "Qwen/Qwen2.5-Coder-7B-Instruct"
    }

    def __init__(self, name, load_model=True):
        super().__init__()
        self.name = name
        self.model = None
        self.tokenizer = None

        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=QwenModel.model_ids[name],
                add_special_tokens=True
            )

    def generate_chat_template(self, tokenizer, system_prompt: str, user_prompt: str, assistant_answer: str = ""):
        messages = []
        if system_prompt:
            messages.append({"role": "system", "content": system_prompt})

        messages.append({"role": "user", "content": user_prompt})

        if assistant_answer:
            messages.append({"role": "assistant", "content": assistant_answer})

        return self.apply_chat_template(
            messages=messages,
            add_generation_prompt=True,
            tokenizer=tokenizer
        )
    
    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt,
        )
        # prompt = [prompt] 

        answers = self.call(
            prompt=prompt,
            max_tokens=1024,
            top_k=50,
            top_p=0.95,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        return answers if num_samples > 1 else answers[0]
    
    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=1024,
            top_k=50,
            top_p=0.95,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        return answers

class StarCoderModel(HFModel):
    model_ids = {
        "starcoder2:15b": "bigcode/starcoder2-15b-instruct-v0.1"
    }

    def __init__(self, name, load_model=True):
        super().__init__()
        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=StarCoderModel.model_ids[name],
                add_special_tokens=True
            )

    def generate_prompt(self, system_prompt, user_prompt, assistant_answer=""):
        prompt = ""
        if system_prompt:
            prompt += system_prompt.strip() + "\n"
        prompt += user_prompt.strip()
        if assistant_answer:
            prompt += "\n" + assistant_answer.strip()
        return prompt

    def generate_chat_template(self, tokenizer, system_prompt, user_prompt, assistant_answer=""):
        return self.generate_prompt(system_prompt, user_prompt, assistant_answer)

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = [self.generate_prompt(system_prompt, user_prompt)]
        answers = self.call(
            prompt=prompt,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        return answers if num_samples > 1 else answers[0]

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        # batch_size = len(prompts)
        # batch_responses = []

        # for i in range(0, num_samples * batch_size, num_samples):
        #     response_parsed = [answer for answer in answers[i:i + num_samples]]
        #     batch_responses.append(response_parsed if num_samples > 1 else response_parsed[0])

        # flat_responses = []
        # for responses in batch_responses:
        #     if isinstance(responses, list):
        #         flat_responses.extend(responses)
        #     else:
        #         flat_responses.append(responses)

        return answers


class VeriGenModel(HFModel):
    model_ids = {
        "codegen-16b-verilog": "shailja/fine-tuned-codegen-16B-Verilog",
        "codegen-6b-verilog": "shailja/fine-tuned-codegen-6B-Verilog",
        "codegen-2b-verilog": "shailja/fine-tuned-codegen-2B-Verilog"
    }

    def __init__(self, name, load_model=True):
        super().__init__()

        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=VeriGenModel.model_ids[name],
                add_special_tokens=True
            )

    def generate_chat_template(self, tokenizer, system_prompt, user_prompt, assistant_answer: str = ""):
        return system_prompt + user_prompt

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        answer = self.call(
            prompt=prompt,
            max_tokens=512,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        return answer

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=512,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        return answers


class RTLCoderModel(HFModel):

    model_ids = {
        "rtlcoder-deepseek": "ishorn5/RTLCoder-Deepseek-v1.1",
        "rtlcoder-mistral": "ishorn5/RTLCoder-v1.1"
    }

    def __init__(self, name, load_model=True):
        super().__init__()

        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=RTLCoderModel.model_ids[name],
                add_special_tokens=False
            )

    def generate_chat_template(self, tokenizer, system_prompt, user_prompt, assistant_answer: str = ""):
        return system_prompt + user_prompt + assistant_answer

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        answer = self.call(
            prompt=prompt,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )
        return answer

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        answers = self.call(
            prompt=prompts,
            max_tokens=1024,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        return answers


class CodeVModel(HFModel):
    model_ids = {
        "codev-7b": "yang-z/CodeV-CL-7B", # codellama/CodeLlama-7b-Python-hf,
        "codev-code-qwen-7b": "yang-z/CodeV-QW-7B", # codellama/CodeLlama-7b-Python-hf
        "codev-qwen-coder-7b": "yang-z/CodeV-QC-7B", # codellama/CodeLlama-7b-Python-hf
        "codev-all-code-qwen-7b": "yang-z/CodeV-All-CQ", # Qwen/CodeQwen1.5-7B-Chat
        "codev-all-qwen-coder-7b": "yang-z/CodeV-All-QC" # Qwen/CodeQwen1.5-7B-Chat

    }

    def __init__(self, name, load_model=True) -> None:
        super().__init__()

        self.generator = None
        self.tokenizer = None
        if load_model:
            self.generator = pipeline(
                model=CodeVModel.model_ids[name],
                task="text-generation",
                torch_dtype=torch.bfloat16,
                device_map="auto"
            )

    def generate_chat_template(self, tokenizer, system_prompt, user_prompt, assistant_answer: str = ""):
        return system_prompt + user_prompt + assistant_answer

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        result = self.generator(
            prompt,
            max_length=2048,
            num_return_sequences=num_samples,
            temperature=temperature
        )
        response = result[0]["generated_text"]
        return [response]

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        do_sample = True if num_samples > 1 else False  # Required for multiple generations
        results = self.generator(
            prompts,
            max_length=2512,
            num_return_sequences=num_samples,
            temperature=temperature,
            return_full_text=True,
            do_sample=do_sample
        )

        if isinstance(results[0], list):
            flat_results = [r["generated_text"] for batch in results for r in batch]
        else:
            flat_results = [r["generated_text"] for r in results]

        return flat_results


class VeriThoughtsModel(HFModel):
    model_ids = {
        "verithoughts-r:14b": "nyu-dice-lab/VeriThoughts-Reasoning-14B",
        "verithoughts-r:7b": "nyu-dice-lab/VeriThoughts-Reasoning-7B",
        "verithoughts-i:7b": "nyu-dice-lab/VeriThoughts-Instruct-7B"
    }

    def __init__(self, name, load_model=True, lora_path=None, merge_lora=False):
        super().__init__()

        self.name = name

        if "-r" in self.name:
            self.max_tokens = 16384
        else:
            self.max_tokens = 1024

        self.model = None
        self.tokenizer = None
        if load_model:
            self.model, self.tokenizer = self.load(
                model_id=self.model_ids[name],
                add_special_tokens=True,
                lora_path=lora_path,
                merge_lora=merge_lora
            )

    def generate_chat_template(self, tokenizer, system_prompt, user_prompt, assistant_answer=""):
        messages = []

        if system_prompt:
            messages.append({"role": "system", "content": system_prompt})

        messages.append({"role": "user", "content": user_prompt})
        if assistant_answer:
            messages.append({"role": "assistant", "content": assistant_answer})

        return self.apply_chat_template(
            messages=messages,
            add_generation_prompt=False,
            tokenizer=tokenizer,
        )

    def message(self, system_prompt, user_prompt, temperature=0.1, num_samples=1):
        prompt = self.generate_chat_template(
            tokenizer=self.tokenizer,
            system_prompt=system_prompt,
            user_prompt=user_prompt
        )
        prompt = [prompt]
        answers = self.call(
            prompt=prompt,
            max_tokens=self.max_tokens,
            top_k=50,
            top_p=0.95,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        batch_responses = []
        for i in range(0, num_samples, 1):
            batch_responses.append(answers[i])

        return batch_responses if num_samples > 1 else batch_responses[0]

    def message_batch(self, prompts, temperature=0.1, num_samples=1):
        responses = self.call(
            prompt=prompts,
            max_tokens=self.max_tokens,
            top_k=50,
            top_p=1,
            temperature=temperature,
            terminators=None,
            num_return_sequences=num_samples
        )

        parsed = [ans for ans in responses]
        return parsed


def get_model(name: str, load_model=True, lora_path=None, merge_lora=False):
    if name in GPTModel.names:
        return GPTModel(
            name=name
        )

    if name in AnthropicModel.model_ids.keys():
        return AnthropicModel(name=name)

    if name in RTLCoderModel.model_ids.keys():
        return RTLCoderModel(
            name=name,
            load_model=load_model
        )

    if name in VeriGenModel.model_ids.keys():
        return VeriGenModel(
            name=name,
            load_model=load_model
        )

    if name in MistralModel.model_ids.keys():
        return MistralModel(
            name=name,
            load_model=load_model
        )

    if name in LlamaModel.model_ids.keys():
        return LlamaModel(
            name=name,
            load_model=load_model
        )

    if name in CodeLlamaModel.model_ids.keys():
        return CodeLlamaModel(
            name=name,
            load_model=load_model
        )

    if name in QwenModel.model_ids.keys():
        return QwenModel(
            name=name,
            load_model=load_model
        )

    if name in DeepSeekModel.model_ids.keys():
        return DeepSeekModel(
            name=name
        )

    if name in DeepSeekCoderModel.model_ids.keys():
        return DeepSeekCoderModel(
            name=name
        )

    if name in StarCoderModel.model_ids.keys():
        return StarCoderModel(
            name=name,
            load_model=load_model
        )

    if name in CodeVModel.model_ids.keys():
        return CodeVModel(
            name=name,
            load_model=load_model
        )

    if name in VeriThoughtsModel.model_ids.keys():
        return VeriThoughtsModel(
            name=name,
            load_model=load_model,
            lora_path=lora_path,
            merge_lora=merge_lora
        )

    print(f"[ERROR] Invalid Model name: {name}")
    sys.exit(0)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--name', type=str, help="Model name", required=True)
    args = parser.parse_args()

    name = args.name

    logger = get_logger('model.log')

    gpt_model = GPTModel(
        name='gpt-3.5-turbo'
    )

    answer = gpt_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )

    logger.info(f"YELLOW: GPT Answer@1 is {answer[0]}")

    llama_model = LlamaModel(
        name='llama3.1:8b',
    )

    answer = llama_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )

    logger.info(f"YELLOW: Llama Answer@1 is {answer[0][0]}")

    codellama_model = CodeLlamaModel(
        name='codellama:70b',
    )

    answer = codellama_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )

    logger.info(f"YELLOW: Code Llama Answer@1 is {answer[0][0]}")

    mistral_model = MistralModel(
        name='mixtral',
    )
    answer = mistral_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )

    logger.info(f"YELLOW: Mixtral Answer@1 is {answer[0][0]}")

    rtlcoder_model = RTLCoderModel(
        name='rtlcoder-deepseek',
    )
    answer = rtlcoder_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )

    logger.info(f"YELLOW: RTLCoder Answer@1 is {answer}")

    starcoder_model = StarCoderModel(
        name='starcoder2:15b',
    )
    answer = starcoder_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )
    logger.info(f"YELLOW: Star Coder Answer@1 is {answer[0][0]}")

    verigen_model = VeriGenModel(
        name='codegen-6b-verilog'
    )
    answer = verigen_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )

    logger.info(f"YELLOW: VeriGen Answer@1 is {answer}")

    deepseek_model = DeepSeekModel(
        name="deepseek-v3"
    )
    answer = deepseek_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )
    logger.info(f"YELLOW: DeepSeek Answer@1 is {answer}")

    verithoughts_model = VeriThoughtsModel(
        name='verithoughts-i:7b',
    )
    answer = verithoughts_model.message(
        system_prompt=SYS_PROMPT_P1,
        user_prompt=USER_INSTRUCTION_P1
    )
    logger.info(f"YELLOW: VeriThoughts Answer@1 is {answer[0][0]}")


if __name__ == '__main__':
    main()
